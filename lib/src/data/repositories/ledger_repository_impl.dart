import 'package:drift/drift.dart' show Value;

import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../../domain/entities/day_book_entity.dart';
import '../../domain/entities/ledger_entry_entity.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/party_ledger_entity.dart';
import '../../domain/failures/business_failure.dart';
import '../../domain/repositories/ledger_repository.dart';
import '../base/repository.dart';
import '../mappers/entry_date_mapper.dart';
import '../mappers/ledger_entry_mapper.dart';
import '../mappers/party_mapper.dart';
import '../services/database/ledger_database_service.dart';

final class LedgerRepositoryImpl extends Repository
    implements LedgerRepository {
  LedgerRepositoryImpl({
    required this.database,
    required this.now,
    required this.newId,
    required super.crashReporter,
  });

  final LedgerDatabaseService database;
  final DateTime Function() now;
  final String Function() newId;

  static const _partyMapper = PartyMapper();
  static const _entryMapper = LedgerEntryMapper();

  @override
  Stream<PartyLedgerEntity?> watchLedger(String partyId) {
    return database.watchPartyWithEntries(partyId).map((row) {
      if (row == null) return null;

      return PartyLedgerEntity(
        party: _partyMapper.toEntity(row.party),
        entries: row.entries.map(_entryMapper.toEntity).toList(),
      );
    });
  }

  @override
  Stream<DayBookEntity> watchDayBook(DateTime date) {
    return database.watchEntriesOn(EntryDateMapper.toText(date)).map((rows) {
      return DayBookEntity(
        lines: [
          for (final row in rows)
            (
              party: _partyMapper.toEntity(row.party),
              entry: _entryMapper.toEntity(row.entry),
            ),
        ],
      );
    });
  }

  @override
  Future<Result<String, BusinessFailure>> saveTrade({
    required String? id,
    required String partyId,
    required DateTime date,
    required EggType eggType,
    required int quantity,
    required Money unitPrice,
    required Money paid,
  }) {
    return _saveEntry(
      id,
      LedgerEntriesCompanion(
        partyId: Value(partyId),
        entryDate: Value(EntryDateMapper.toText(date)),
        eggType: Value(eggType.name),
        quantity: Value(quantity),
        unitPrice: Value(unitPrice.paisa),
        paid: Value(paid.paisa),
      ),
    );
  }

  @override
  Future<Result<String, BusinessFailure>> savePayment({
    required String? id,
    required String partyId,
    required DateTime date,
    required Money amount,
  }) {
    return _saveEntry(
      id,
      LedgerEntriesCompanion(
        partyId: Value(partyId),
        entryDate: Value(EntryDateMapper.toText(date)),
        paid: Value(amount.paisa),
      ),
    );
  }

  Future<Result<String, BusinessFailure>> _saveEntry(
    String? id,
    LedgerEntriesCompanion entry,
  ) {
    return asyncGuard(() async {
      final time = Value(now().millisecondsSinceEpoch);
      if (id != null) {
        await database.updateEntry(id, entry.copyWith(updatedAt: time));

        return id;
      }

      final createdId = newId();
      await database.insertEntry(
        entry.copyWith(id: Value(createdId), createdAt: time, updatedAt: time),
      );

      return createdId;
    });
  }

  @override
  Future<Result<Unit, BusinessFailure>> deleteEntry(String id) {
    return asyncGuard(() async {
      final time = Value(now().millisecondsSinceEpoch);
      await database.updateEntry(
        id,
        LedgerEntriesCompanion(updatedAt: time, deletedAt: time),
      );

      return Unit.value;
    });
  }
}
