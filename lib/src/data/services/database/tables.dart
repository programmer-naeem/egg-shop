import 'package:drift/drift.dart';

// Every record has a random text id, the time it last changed, and a
// deletion mark instead of being removed. That is what lets two copies of
// the books be merged, from Google Drive today or from a server later.
// Times are milliseconds since the epoch in UTC. Amounts are paisa.

@DataClassName('PartyRow')
@TableIndex(name: 'parties_by_type', columns: {#type})
class Parties extends Table {
  TextColumn get id => text()();

  /// `PartyType.name`.
  TextColumn get type => text()();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get note => text()();
  IntColumn get openingDue => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LedgerEntryRow')
@TableIndex(name: 'entries_by_party', columns: {#partyId, #entryDate})
@TableIndex(name: 'entries_by_date', columns: {#entryDate})
class LedgerEntries extends Table {
  TextColumn get id => text()();
  TextColumn get partyId => text()();

  /// `YYYY-MM-DD`: a business day, the same in every time zone.
  TextColumn get entryDate => text()();

  /// `EggType.name` for a trade; null, with [quantity] and [unitPrice], for
  /// a payment.
  TextColumn get eggType => text().nullable()();
  IntColumn get quantity => integer().nullable()();
  IntColumn get unitPrice => integer().nullable()();
  IntColumn get paid => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One row, `id` 1: what is known about the copies kept off this phone.
/// It describes this phone, so it is never part of a backup.
@DataClassName('BackupStateRow')
class BackupStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get isDriveConnected =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastSyncedAt => integer().nullable()();

  /// The newest `updatedAt` that Drive already has.
  IntColumn get syncedThrough => integer().withDefault(const Constant(0))();
  IntColumn get lastExportedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
