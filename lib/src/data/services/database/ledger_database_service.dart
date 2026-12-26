import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'ledger_database_service.g.dart';

typedef AccountRow = ({PartyRow party, int due, String? lastEntryDate});
typedef PartyEntryRow = ({PartyRow party, LedgerEntryRow entry});
typedef PartyWithEntriesRow = ({PartyRow party, List<LedgerEntryRow> entries});
typedef BookRows = ({List<PartyRow> parties, List<LedgerEntryRow> entries});
typedef BackupStateSnapshot = ({
  BackupStateRow? state,
  int latestChange,
  bool hasRecords,
});

/// The books, in SQLite. Holds queries only; the rules live in the domain.
@DriftDatabase(tables: [Parties, LedgerEntries, BackupStates])
class LedgerDatabaseService extends _$LedgerDatabaseService {
  LedgerDatabaseService(super.executor);

  LedgerDatabaseService.onDevice()
    : super(
        driftDatabase(
          name: 'egg_shop',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  static const _backupStateId = 1;

  /// WHY: raise this and add an `onUpgrade` step for every table change.
  /// The phone holds the only copy of the books until the next backup.
  @override
  int get schemaVersion => 1;

  // Parties

  Stream<List<AccountRow>> watchAccounts(String type) {
    return customSelect(
      '''
      SELECT p.*,
             p.opening_due + COALESCE(SUM(
               COALESCE(e.quantity * e.unit_price, 0) - e.paid
             ), 0) AS due,
             MAX(e.entry_date) AS last_entry_date
      FROM parties p
      LEFT JOIN ledger_entries e
        ON e.party_id = p.id AND e.deleted_at IS NULL
      WHERE p.type = ? AND p.deleted_at IS NULL
      GROUP BY p.id
      ORDER BY due DESC, p.name
      ''',
      variables: [Variable.withString(type)],
      readsFrom: {parties, ledgerEntries},
    ).map((row) {
      return (
        party: parties.map(row.data),
        due: row.read<int>('due'),
        lastEntryDate: row.readNullable<String>('last_entry_date'),
      );
    }).watch();
  }

  Future<PartyRow?> getParty(String id) {
    final query = select(parties)
      ..where((party) => party.id.equals(id) & party.deletedAt.isNull());

    return query.getSingleOrNull();
  }

  Future<void> insertParty(PartiesCompanion party) {
    return into(parties).insert(party);
  }

  Future<int> updateParty(String id, PartiesCompanion changes) {
    final query = update(parties)
      ..where((party) => party.id.equals(id) & party.deletedAt.isNull());

    return query.write(changes);
  }

  // Ledger entries

  Stream<PartyWithEntriesRow?> watchPartyWithEntries(String partyId) {
    final query = select(parties).join([
      leftOuterJoin(
        ledgerEntries,
        ledgerEntries.partyId.equalsExp(parties.id) &
            ledgerEntries.deletedAt.isNull(),
      ),
    ])..where(parties.id.equals(partyId) & parties.deletedAt.isNull());

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;

      return (
        party: rows.first.readTable(parties),
        entries: [for (final row in rows) ?row.readTableOrNull(ledgerEntries)],
      );
    });
  }

  Stream<List<PartyEntryRow>> watchEntriesOn(String date) {
    final query =
        select(ledgerEntries).join([
            innerJoin(parties, parties.id.equalsExp(ledgerEntries.partyId)),
          ])
          ..where(
            ledgerEntries.entryDate.equals(date) &
                ledgerEntries.deletedAt.isNull() &
                parties.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(ledgerEntries.createdAt)]);

    return query.watch().map((rows) {
      return [
        for (final row in rows)
          (party: row.readTable(parties), entry: row.readTable(ledgerEntries)),
      ];
    });
  }

  Future<void> insertEntry(LedgerEntriesCompanion entry) {
    return into(ledgerEntries).insert(entry);
  }

  Future<int> updateEntry(String id, LedgerEntriesCompanion changes) {
    final query = update(ledgerEntries)
      ..where((entry) => entry.id.equals(id) & entry.deletedAt.isNull());

    return query.write(changes);
  }

  // Backup

  /// Every record, deleted ones included, read in one moment.
  Future<BookRows> readBooks() {
    return transaction(() async {
      return (
        parties: await select(parties).get(),
        entries: await select(ledgerEntries).get(),
      );
    });
  }

  /// Takes in each incoming record that is new here, or changed later than
  /// the copy here. All of them go in, or none do.
  Future<void> mergeBooks(BookRows incoming) {
    return batch((batch) {
      batch
        ..insertAll(
          parties,
          incoming.parties,
          onConflict: DoUpdate<$PartiesTable, PartyRow>.withExcluded(
            (old, excluded) => PartiesCompanion.custom(
              type: excluded.type,
              name: excluded.name,
              phone: excluded.phone,
              note: excluded.note,
              openingDue: excluded.openingDue,
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              deletedAt: excluded.deletedAt,
            ),
            where: (old, excluded) =>
                excluded.updatedAt.isBiggerThan(old.updatedAt),
          ),
        )
        ..insertAll(
          ledgerEntries,
          incoming.entries,
          onConflict:
              DoUpdate<$LedgerEntriesTable, LedgerEntryRow>.withExcluded(
                (old, excluded) => LedgerEntriesCompanion.custom(
                  partyId: excluded.partyId,
                  entryDate: excluded.entryDate,
                  eggType: excluded.eggType,
                  quantity: excluded.quantity,
                  unitPrice: excluded.unitPrice,
                  paid: excluded.paid,
                  createdAt: excluded.createdAt,
                  updatedAt: excluded.updatedAt,
                  deletedAt: excluded.deletedAt,
                ),
                where: (old, excluded) =>
                    excluded.updatedAt.isBiggerThan(old.updatedAt),
              ),
        );
    });
  }

  Stream<BackupStateSnapshot> watchBackupState() {
    return customSelect(
      '''
      SELECT s.*, c.latest_change
      FROM (
        SELECT MAX(updated_at) AS latest_change FROM (
          SELECT updated_at FROM parties
          UNION ALL SELECT updated_at FROM ledger_entries
        )
      ) c
      LEFT JOIN backup_states s ON s.id = $_backupStateId
      ''',
      readsFrom: {parties, ledgerEntries, backupStates},
    ).map((row) {
      final latestChange = row.readNullable<int>('latest_change');

      return (
        state: row.data['id'] == null ? null : backupStates.map(row.data),
        latestChange: latestChange ?? 0,
        hasRecords: latestChange != null,
      );
    }).watchSingle();
  }

  Future<void> saveBackupState(BackupStatesCompanion changes) {
    return into(
      backupStates,
    ).insertOnConflictUpdate(changes.copyWith(id: const Value(_backupStateId)));
  }
}
