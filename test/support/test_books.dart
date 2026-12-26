import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:egg_shop/src/core/base/result.dart';
import 'package:egg_shop/src/data/repositories/ledger_repository_impl.dart';
import 'package:egg_shop/src/data/repositories/party_repository_impl.dart';
import 'package:egg_shop/src/data/services/database/ledger_database_service.dart';
import 'package:egg_shop/src/domain/entities/ledger_entry_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';

import '../core/base/fake_crash_reporter.dart';

/// A real SQLite database in memory. Streams close at once, so a widget
/// test ends with no timer left over.
LedgerDatabaseService memoryDatabase() {
  // WHY: a test may play two phones, each with a database of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  return LedgerDatabaseService(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

T dataOf<T, E>(Result<T, E> result) => switch (result) {
  Success(:final data) => data,
  Error(:final error) => throw TestResultError(error),
};

class TestResultError implements Exception {
  TestResultError(this.error);

  final Object? error;

  @override
  String toString() => 'Expected Success, got Error($error)';
}

/// One phone's books: a database with the real repositories over it, a
/// clock that moves a minute per write, and ids that count up.
class TestBooks {
  TestBooks({this.phone = 'phone', DateTime? start})
    : time = start ?? DateTime(2026, 12, 25, 9);

  final String phone;
  DateTime time;
  int _lastId = 0;

  final LedgerDatabaseService database = memoryDatabase();

  DateTime now() => time = time.add(const Duration(minutes: 1));
  String newId() => '$phone-${++_lastId}';

  late final parties = PartyRepositoryImpl(
    database: database,
    now: now,
    newId: newId,
    crashReporter: FakeCrashReporter(),
  );
  late final ledger = LedgerRepositoryImpl(
    database: database,
    now: now,
    newId: newId,
    crashReporter: FakeCrashReporter(),
  );

  Future<String> addParty({
    String name = 'Rahim Store',
    PartyType type = PartyType.dukan,
    Money openingDue = Money.zero,
  }) async {
    return dataOf(
      await parties.saveParty(
        id: null,
        type: type,
        name: name,
        phone: '',
        note: '',
        openingDue: openingDue,
      ),
    );
  }

  Future<String> trade(
    String partyId, {
    String? id,
    DateTime? date,
    EggType eggType = EggType.hen,
    int quantity = 100,
    Money unitPrice = const Money(1150),
    Money paid = Money.zero,
  }) async {
    return dataOf(
      await ledger.saveTrade(
        id: id,
        partyId: partyId,
        date: date ?? DateTime(2026, 12, 25),
        eggType: eggType,
        quantity: quantity,
        unitPrice: unitPrice,
        paid: paid,
      ),
    );
  }

  Future<String> pay(String partyId, Money amount, {DateTime? date}) async {
    return dataOf(
      await ledger.savePayment(
        id: null,
        partyId: partyId,
        date: date ?? DateTime(2026, 12, 25),
        amount: amount,
      ),
    );
  }

  Future<Money> dueOf(String partyId) async {
    return (await ledger.watchLedger(partyId).first)!.due;
  }

  Future<void> close() => database.close();
}
