import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egg_shop/src/core/base/result.dart';
import 'package:egg_shop/src/core/base/unit.dart';
import 'package:egg_shop/src/data/repositories/backup_repository_impl.dart';
import 'package:egg_shop/src/data/services/files/backup_file_service.dart';
import 'package:egg_shop/src/data/services/google/google_auth_service.dart';
import 'package:egg_shop/src/data/services/network/drive/drive_client.dart';
import 'package:egg_shop/src/domain/entities/backup_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/failures/business_failure.dart';
import 'package:egg_shop/src/domain/use_cases/backup_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/base/fake_crash_reporter.dart';
import '../../support/test_books.dart';

/// A folder with at most one file in it. Null means the user cancels.
class _FakeFiles implements BackupFileService {
  Uint8List? content;
  String? name;
  bool isCancelled = false;

  @override
  Future<bool> save({required String name, required Uint8List bytes}) async {
    if (isCancelled) return false;
    this.name = name;
    content = bytes;

    return true;
  }

  @override
  Future<bool> share({required String name, required Uint8List bytes}) {
    return save(name: name, bytes: bytes);
  }

  @override
  Future<Uint8List?> pick() async => content;
}

/// One Google account, shared by the phones in a test.
class _FakeGoogle implements DriveClient {
  final Map<String, String> files = {};
  String validToken = 'token-1';
  bool isOffline = false;
  int uploads = 0;

  void _check(String authorization) {
    final request = RequestOptions();
    if (isOffline) {
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );
    }
    if (authorization != 'Bearer $validToken') {
      throw DioException.badResponse(
        statusCode: 401,
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: 401),
      );
    }
  }

  HttpResponse<T> _reply<T>(T data) {
    return HttpResponse(data, Response(requestOptions: RequestOptions()));
  }

  @override
  Future<HttpResponse<dynamic>> searchFiles(
    String authorization, {
    required String query,
    required String orderBy,
    String fields = 'files(id)',
  }) async {
    _check(authorization);

    return _reply<dynamic>({
      'files': [
        for (final id in files.keys) {'id': id},
      ],
    });
  }

  @override
  Future<HttpResponse<List<int>>> downloadFile(
    String authorization,
    String id,
  ) async {
    _check(authorization);

    return _reply(utf8.encode(files[id]!));
  }

  @override
  Future<HttpResponse<dynamic>> createFile(
    String authorization,
    Map<String, dynamic> metadata,
  ) async {
    _check(authorization);
    files['file'] = '';

    return _reply<dynamic>({'id': 'file'});
  }

  @override
  Future<HttpResponse<dynamic>> uploadContent(
    String authorization,
    String id,
    String content, {
    String contentType = 'application/json',
  }) async {
    _check(authorization);
    uploads++;
    files[id] = content;

    return _reply<dynamic>({'id': id});
  }
}

class _FakeAuth implements GoogleAuthService {
  _FakeAuth(this.google);

  final _FakeGoogle google;
  bool hasPermission = false;
  bool willUserAgree = true;
  late String _cachedToken = google.validToken;

  @override
  bool isSupported = true;

  @override
  Future<String> accessToken({required bool canAskUser}) async {
    if (!hasPermission) {
      if (!canAskUser) throw const GoogleAccessException(isCancelled: false);
      if (!willUserAgree) throw const GoogleAccessException(isCancelled: true);
      hasPermission = true;
    }

    return _cachedToken;
  }

  @override
  Future<void> clearAccessToken(String token) async {
    _cachedToken = google.validToken;
  }

  @override
  Future<void> signOut() async {}
}

class _Phone {
  _Phone(_FakeGoogle google, String name, {DateTime? start})
    : books = TestBooks(phone: name, start: start),
      auth = _FakeAuth(google),
      drive = google;

  final TestBooks books;
  final _FakeAuth auth;
  final _FakeGoogle drive;
  final files = _FakeFiles();

  late final backup = BackupRepositoryImpl(
    database: books.database,
    files: files,
    googleAuth: auth,
    drive: drive,
    now: books.now,
    crashReporter: FakeCrashReporter(),
  );

  Future<Result<Unit, BusinessFailure>> sync({bool canAskUser = true}) {
    return backup.syncWithDrive(canAskUser: canAskUser);
  }

  Future<BackupStatusEntity> status() => backup.watchStatus().first;
}

void main() {
  late _FakeGoogle google;
  late _Phone phone;
  late _Phone otherPhone;

  setUp(() {
    google = _FakeGoogle();
    phone = _Phone(google, 'a');
    otherPhone = _Phone(google, 'b', start: DateTime(2026, 12, 25, 15));
  });
  tearDown(() async {
    await phone.books.close();
    await otherPhone.books.close();
  });

  BusinessFailure failureOf(Object result) => switch (result) {
    Error<Object?, BusinessFailure>(:final error) => error,
    _ => throw StateError('Expected an Error, got $result'),
  };

  group('the backup file', () {
    test('carries the whole account to an empty phone', () async {
      final id = await phone.books.addParty(openingDue: const Money.taka(2000));
      await phone.books.trade(id, paid: const Money.taka(500));
      await phone.books.pay(id, const Money(9950));
      expect(dataOf(await phone.backup.saveBackupFile()), isTrue);
      expect(phone.files.name, 'egg-shop-2026-12-25.json');

      otherPhone.files.content = phone.files.content;
      final imported = dataOf(await otherPhone.backup.importBackupFile());

      expect(imported, (parties: 1, entries: 2));
      expect(await otherPhone.books.dueOf(id), await phone.books.dueOf(id));
    });

    test('brought in twice changes nothing the second time', () async {
      final id = await phone.books.addParty();
      await phone.books.trade(id);
      await phone.backup.saveBackupFile();
      final due = await phone.books.dueOf(id);

      await phone.backup.importBackupFile();
      await phone.backup.importBackupFile();

      expect(await phone.books.dueOf(id), due);
    });

    test('never brings an old copy over a newer one', () async {
      final id = await phone.books.addParty();
      final tradeId = await phone.books.trade(id);
      final deletedId = await phone.books.trade(id);
      await phone.backup.saveBackupFile();
      await phone.books.trade(id, id: tradeId, quantity: 200);
      await phone.books.ledger.deleteEntry(deletedId);

      await phone.backup.importBackupFile();

      expect(await phone.books.dueOf(id), const Money.taka(2300));
    });

    test('is refused whole when anything in it is wrong', () async {
      final id = await phone.books.addParty();
      await phone.books.trade(id);
      await phone.backup.saveBackupFile();
      final good = utf8.decode(phone.files.content!);

      final broken = {
        'not json': 'hello',
        'other json': '[1, 2]',
        'another app': '{"name": "x"}',
        'other format': good.replaceFirst('egg-shop-backup', 'other'),
        'newer version': good.replaceFirst('"version":1', '"version":99'),
        'unknown egg': good.replaceFirst('"hen"', '"ostrich"'),
        'impossible day': good.replaceFirst('2026-12-25"', '2026-02-31"'),
        'negative eggs': good.replaceFirst('"quantity":100', '"quantity":-1'),
        'half a trade': good.replaceFirst(
          '"unitPrice":1150',
          '"unitPrice":null',
        ),
        'lost party': good.replaceFirst('"partyId":"a-1"', '"partyId":"z"'),
        'wrong type': good.replaceFirst('"paid":0', '"paid":"zero"'),
      };
      for (final MapEntry(key: what, value: content) in broken.entries) {
        expect(content, isNot(good), reason: what);
        otherPhone.files.content = utf8.encode(content);
        final result = await otherPhone.backup.importBackupFile();

        expect(failureOf(result), isA<InvalidInput>(), reason: what);
      }
      final books = await otherPhone.books.database.readBooks();
      expect(books.parties, isEmpty);
      expect(books.entries, isEmpty);
    });

    test('cancelling is not an error and not a backup', () async {
      await phone.books.addParty();
      phone.files.isCancelled = true;

      expect(dataOf(await phone.backup.saveBackupFile()), isFalse);
      expect(dataOf(await phone.backup.importBackupFile()), isNull);
      expect((await phone.status()).lastExportedAt, isNull);
    });
  });

  group('sync with Drive', () {
    test('makes one file, then keeps using it', () async {
      final id = await phone.books.addParty();
      dataOf(await phone.sync());
      await phone.books.trade(id);
      dataOf(await phone.sync());

      expect(google.files, hasLength(1));
      expect(google.uploads, 2);
      final status = await phone.status();
      expect(status.isDriveConnected, isTrue);
      expect(status.hasUnsyncedChanges, isFalse);
    });

    test('knows when something new is not in Drive yet', () async {
      final id = await phone.books.addParty();
      await phone.sync();
      await phone.books.trade(id);

      expect((await phone.status()).hasUnsyncedChanges, isTrue);
    });

    test('restores the books on a new phone', () async {
      final id = await phone.books.addParty(openingDue: const Money.taka(10));
      await phone.books.trade(id);
      await phone.sync();

      dataOf(await otherPhone.sync());

      expect(await otherPhone.books.dueOf(id), const Money.taka(1160));
    });

    test('brings two phones to the same books, both ways', () async {
      final id = await phone.books.addParty();
      final deletedId = await phone.books.trade(id);
      await phone.sync();
      await otherPhone.sync();
      await phone.books.trade(id, quantity: 10);
      await otherPhone.books.ledger.deleteEntry(deletedId);
      await otherPhone.books.pay(id, const Money.taka(15));

      await phone.sync();
      await otherPhone.sync();
      await phone.sync();

      expect(await phone.books.dueOf(id), const Money.taka(100));
      expect(await otherPhone.books.dueOf(id), const Money.taka(100));
    });

    test('fills a file that an earlier sync left empty', () async {
      google.files['file'] = '';
      await phone.books.addParty();

      dataOf(await phone.sync());

      expect(google.files['file'], contains('Rahim Store'));
    });

    test('never uploads over a file it cannot read', () async {
      google.files['file'] = '{"format":"egg-shop-backup","version":99}';
      await phone.books.addParty();

      expect(await phone.sync(), isA<Error<Unit, BusinessFailure>>());
      expect(google.uploads, 0);
    });

    test('gets a fresh token when Google refuses the old one', () async {
      await phone.sync();
      google.validToken = 'token-2';

      dataOf(await phone.sync(canAskUser: false));
    });

    test('says why it failed, and leaves the books alone', () async {
      await phone.books.addParty();
      phone.auth.willUserAgree = false;
      expect(failureOf(await phone.sync()), isA<Cancelled>());
      expect(
        failureOf(await phone.sync(canAskUser: false)),
        isA<Unauthenticated>(),
      );

      phone.auth.willUserAgree = true;
      google.isOffline = true;
      expect(failureOf(await phone.sync()), isA<Unreachable>());
      expect((await phone.status()).lastSyncedAt, isNull);
      expect((await phone.status()).hasRecords, isTrue);
    });

    test('two syncs at once run as one', () async {
      await phone.books.addParty();

      await Future.wait([phone.sync(), phone.sync(canAskUser: false)]);

      expect(google.uploads, 1);
    });

    test('records from a file still go to Drive', () async {
      final id = await phone.books.addParty();
      await phone.books.trade(id);
      await phone.backup.saveBackupFile();
      await otherPhone.books.addParty();
      await otherPhone.sync();
      otherPhone.files.content = phone.files.content;

      await otherPhone.backup.importBackupFile();

      expect((await otherPhone.status()).hasUnsyncedChanges, isTrue);
    });
  });

  group('the scheduler', () {
    test('waits until the user has turned Drive on', () async {
      await phone.books.addParty();
      final autoSync = AutoSyncWithDriveUseCase(phone.backup);

      expect(dataOf(await autoSync(phone.books.time)), isFalse);

      await phone.sync();
      await phone.books.addParty(name: 'New');
      expect(dataOf(await autoSync(phone.books.time)), isFalse);

      final later = phone.books.time.add(const Duration(hours: 1));
      expect(dataOf(await autoSync(later)), isTrue);
      expect((await phone.status()).hasUnsyncedChanges, isFalse);
    });

    test('stops when the user turns Drive off', () async {
      await phone.sync();
      dataOf(await phone.backup.disconnectDrive());
      await phone.books.addParty();
      final later = phone.books.time.add(const Duration(days: 1));

      final autoSync = AutoSyncWithDriveUseCase(phone.backup);

      expect(dataOf(await autoSync(later)), isFalse);
    });
  });
}
