import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart' show DioException;
import 'package:drift/drift.dart' show Value;

import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../../domain/entities/backup_entity.dart';
import '../../domain/failures/business_failure.dart';
import '../../domain/repositories/backup_repository.dart';
import '../base/repository.dart';
import '../failures/infra_failure.dart';
import '../mappers/backup_mapper.dart';
import '../mappers/entry_date_mapper.dart';
import '../models/backup_model.dart';
import '../services/database/ledger_database_service.dart';
import '../services/files/backup_file_service.dart';
import '../services/google/google_auth_service.dart';
import '../services/network/drive/drive_client.dart';

final class BackupRepositoryImpl extends Repository
    implements BackupRepository {
  BackupRepositoryImpl({
    required this.database,
    required this.files,
    required this.googleAuth,
    required this.drive,
    required this.now,
    required super.crashReporter,
  });

  final LedgerDatabaseService database;
  final BackupFileService files;
  final GoogleAuthService googleAuth;
  final DriveClient drive;
  final DateTime Function() now;

  static const _mapper = BackupMapper();
  static const _driveFileName = 'egg-shop-backup.json';

  /// The sync that is running. A tap on the button while the scheduler
  /// syncs joins that one; two at once could overwrite each other in Drive.
  Future<Result<Unit, BusinessFailure>>? _runningSync;

  @override
  Stream<BackupStatusEntity> watchStatus() {
    return database.watchBackupState().map((snapshot) {
      final state = snapshot.state;

      return BackupStatusEntity(
        isDriveSupported: googleAuth.isSupported,
        isDriveConnected: state?.isDriveConnected ?? false,
        lastSyncedAt: _toDate(state?.lastSyncedAt),
        lastExportedAt: _toDate(state?.lastExportedAt),
        hasUnsyncedChanges: snapshot.latestChange > (state?.syncedThrough ?? 0),
        hasRecords: snapshot.hasRecords,
      );
    });
  }

  @override
  Future<Result<bool, BusinessFailure>> saveBackupFile() {
    return _export(files.save);
  }

  @override
  Future<Result<bool, BusinessFailure>> shareBackupFile() {
    return _export(files.share);
  }

  Future<Result<bool, BusinessFailure>> _export(
    Future<bool> Function({required String name, required Uint8List bytes})
    deliver,
  ) {
    return asyncGuard(() async {
      final exportedAt = now();
      final content = _encode(await database.readBooks(), exportedAt);
      final isDelivered = await deliver(
        name: 'egg-shop-${EntryDateMapper.toText(exportedAt)}.json',
        bytes: utf8.encode(content),
      );
      if (isDelivered) {
        await database.saveBackupState(
          BackupStatesCompanion(
            lastExportedAt: Value(exportedAt.millisecondsSinceEpoch),
          ),
        );
      }

      return isDelivered;
    });
  }

  @override
  Future<Result<ImportedBackup?, BusinessFailure>> importBackupFile() {
    return asyncGuard<ImportedBackup?>(
      () async {
        final bytes = await files.pick();
        if (bytes == null) return null;

        final books = _decode(bytes);
        await database.mergeBooks(books);
        // WHY: records from a file can be older than the last sync, so
        // their dates do not show that Drive has never seen them.
        await database.saveBackupState(
          const BackupStatesCompanion(syncedThrough: Value(0)),
        );

        return (
          parties: books.parties.where((row) => row.deletedAt == null).length,
          entries: books.entries.where((row) => row.deletedAt == null).length,
        );
      },
      recover: (failure) => failure is ParsingFailure
          ? const Error(BusinessFailure.invalidInput())
          : null,
    );
  }

  @override
  Future<Result<Unit, BusinessFailure>> syncWithDrive({
    required bool canAskUser,
  }) {
    return _runningSync ??= _sync(canAskUser: canAskUser).whenComplete(() {
      _runningSync = null;
    });
  }

  Future<Result<Unit, BusinessFailure>> _sync({required bool canAskUser}) {
    return asyncGuard(() async {
      await _withAccessToken(canAskUser: canAskUser, (authorization) async {
        final fileId = await _findDriveFile(authorization);
        if (fileId != null) await _mergeFromDrive(authorization, fileId);

        final books = await database.readBooks();
        final syncedAt = now();
        await drive.uploadContent(
          authorization,
          fileId ?? await _createDriveFile(authorization),
          _encode(books, syncedAt),
        );
        await database.saveBackupState(
          BackupStatesCompanion(
            isDriveConnected: const Value(true),
            lastSyncedAt: Value(syncedAt.millisecondsSinceEpoch),
            syncedThrough: Value(_latestChange(books)),
          ),
        );
      });

      return Unit.value;
    });
  }

  @override
  Future<Result<Unit, BusinessFailure>> disconnectDrive() {
    return asyncGuard(() async {
      await googleAuth.signOut();
      await database.saveBackupState(
        const BackupStatesCompanion(isDriveConnected: Value(false)),
      );

      return Unit.value;
    });
  }

  /// WHY a `catch` outside the guard: Google hands out a cached token that
  /// may have expired. A 401 then means "get a fresh one", not a failure.
  Future<void> _withAccessToken(
    Future<void> Function(String authorization) operation, {
    required bool canAskUser,
  }) async {
    final token = await googleAuth.accessToken(canAskUser: canAskUser);
    try {
      await operation('Bearer $token');
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      await googleAuth.clearAccessToken(token);
      final freshToken = await googleAuth.accessToken(canAskUser: canAskUser);
      await operation('Bearer $freshToken');
    }
  }

  Future<String?> _findDriveFile(String authorization) async {
    final response = await drive.searchFiles(
      authorization,
      query: "name = '$_driveFileName' and trashed = false",
      // WHY: if two phones ever make a file each, both settle on the first.
      orderBy: 'createdTime',
    );

    return switch (response.data) {
      {'files': [{'id': final String id}, ...]} => id,
      {'files': []} => null,
      _ => throw const FormatException('Unexpected reply from Drive'),
    };
  }

  Future<String> _createDriveFile(String authorization) async {
    final response = await drive.createFile(authorization, const {
      'name': _driveFileName,
      'mimeType': 'application/json',
    });

    return switch (response.data) {
      {'id': final String id} => id,
      _ => throw const FormatException('Unexpected reply from Drive'),
    };
  }

  Future<void> _mergeFromDrive(String authorization, String fileId) async {
    final response = await drive.downloadFile(authorization, fileId);
    // WHY: the file is empty when an earlier first sync stopped between
    // creating it and filling it.
    if (response.data.isEmpty) return;
    await database.mergeBooks(_decode(response.data));
  }

  String _encode(BookRows books, DateTime exportedAt) {
    return jsonEncode(_mapper.toModel(books, exportedAt: exportedAt).toJson());
  }

  BookRows _decode(List<int> bytes) {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A backup is a JSON object');
    }

    return _mapper.toRows(BackupModel.fromJson(json));
  }

  int _latestChange(BookRows books) {
    return [
      for (final row in books.parties) row.updatedAt,
      for (final row in books.entries) row.updatedAt,
    ].fold(0, (latest, time) => time > latest ? time : latest);
  }

  DateTime? _toDate(int? milliseconds) {
    return milliseconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(milliseconds);
  }
}
