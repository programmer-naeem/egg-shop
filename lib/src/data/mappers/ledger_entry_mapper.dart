import '../../domain/entities/ledger_entry_entity.dart';
import '../../domain/entities/money.dart';
import '../services/database/ledger_database_service.dart';
import 'entry_date_mapper.dart';

class LedgerEntryMapper {
  const LedgerEntryMapper();

  LedgerEntryEntity toEntity(LedgerEntryRow row) {
    final date = EntryDateMapper.toDate(row.entryDate);
    final createdAt = DateTime.fromMillisecondsSinceEpoch(row.createdAt);
    final eggType = row.eggType;
    if (eggType == null) {
      return PaymentEntity(
        id: row.id,
        partyId: row.partyId,
        date: date,
        createdAt: createdAt,
        paid: Money(row.paid),
      );
    }

    return TradeEntity(
      id: row.id,
      partyId: row.partyId,
      date: date,
      createdAt: createdAt,
      eggType: EggType.values.byName(eggType),
      quantity: row.quantity!,
      unitPrice: Money(row.unitPrice!),
      paid: Money(row.paid),
    );
  }
}
