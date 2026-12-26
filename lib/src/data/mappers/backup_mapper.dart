import '../../domain/entities/ledger_entry_entity.dart';
import '../../domain/entities/party_entity.dart';
import '../models/backup_model.dart';
import '../services/database/ledger_database_service.dart';
import 'entry_date_mapper.dart';

/// Crosses between the rows in the database and the backup file.
///
/// [toRows] trusts nothing: the file may come from another app, an old
/// version or a hand edit, and a bad record in the books would break every
/// screen. It throws [FormatException] and takes nothing in.
class BackupMapper {
  const BackupMapper();

  static final Set<String> _partyTypes = PartyType.values
      .asNameMap()
      .keys
      .toSet();
  static final Set<String> _eggTypes = EggType.values.asNameMap().keys.toSet();

  BackupModel toModel(BookRows books, {required DateTime exportedAt}) {
    return BackupModel(
      format: BackupModel.formatName,
      version: BackupModel.currentVersion,
      exportedAt: exportedAt.toUtc().toIso8601String(),
      parties: [
        for (final row in books.parties)
          PartyBackupModel(
            id: row.id,
            type: row.type,
            name: row.name,
            phone: row.phone,
            note: row.note,
            openingDue: row.openingDue,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            deletedAt: row.deletedAt,
          ),
      ],
      entries: [
        for (final row in books.entries)
          EntryBackupModel(
            id: row.id,
            partyId: row.partyId,
            date: row.entryDate,
            eggType: row.eggType,
            quantity: row.quantity,
            unitPrice: row.unitPrice,
            paid: row.paid,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            deletedAt: row.deletedAt,
          ),
      ],
    );
  }

  BookRows toRows(BackupModel model) {
    if (model.format != BackupModel.formatName) {
      throw const FormatException('Not an egg shop backup');
    }
    if (model.version > BackupModel.currentVersion) {
      throw FormatException('Made by a newer app', model.version);
    }

    final partyIds = {for (final party in model.parties) party.id};

    return (
      parties: [for (final party in model.parties) _partyRow(party)],
      entries: [for (final entry in model.entries) _entryRow(entry, partyIds)],
    );
  }

  PartyRow _partyRow(PartyBackupModel model) {
    _require(model.id.isNotEmpty, 'party id', model.id);
    _require(_partyTypes.contains(model.type), 'party type', model.type);
    _require(model.name.isNotEmpty, 'party name', model.id);

    return PartyRow(
      id: model.id,
      type: model.type,
      name: model.name,
      phone: model.phone,
      note: model.note,
      openingDue: model.openingDue,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
      deletedAt: model.deletedAt,
    );
  }

  LedgerEntryRow _entryRow(EntryBackupModel model, Set<String> partyIds) {
    final quantity = model.quantity;
    final unitPrice = model.unitPrice;
    final isTrade =
        _eggTypes.contains(model.eggType) &&
        quantity != null &&
        quantity > 0 &&
        unitPrice != null &&
        unitPrice > 0;
    final isPayment =
        model.eggType == null && quantity == null && unitPrice == null;

    _require(model.id.isNotEmpty, 'entry id', model.id);
    _require(partyIds.contains(model.partyId), 'entry party', model.id);
    _require(isTrade || isPayment, 'entry', model.id);
    _require(model.paid >= 0, 'paid amount', model.id);

    return LedgerEntryRow(
      id: model.id,
      partyId: model.partyId,
      entryDate: EntryDateMapper.toText(EntryDateMapper.toDate(model.date)),
      eggType: model.eggType,
      quantity: quantity,
      unitPrice: unitPrice,
      paid: model.paid,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
      deletedAt: model.deletedAt,
    );
  }

  void _require(bool isValid, String what, Object? source) {
    if (!isValid) throw FormatException('Bad $what in backup', source);
  }
}
