import '../../domain/entities/money.dart';
import '../../domain/entities/party_account_entity.dart';
import '../../domain/entities/party_entity.dart';
import '../services/database/ledger_database_service.dart';
import 'entry_date_mapper.dart';

class PartyMapper {
  const PartyMapper();

  PartyEntity toEntity(PartyRow row) {
    return PartyEntity(
      id: row.id,
      type: PartyType.values.byName(row.type),
      name: row.name,
      phone: row.phone,
      note: row.note,
      openingDue: Money(row.openingDue),
    );
  }

  PartyAccountEntity toAccount(AccountRow row) {
    final lastEntryDate = row.lastEntryDate;

    return PartyAccountEntity(
      party: toEntity(row.party),
      due: Money(row.due),
      lastEntryDate: lastEntryDate == null
          ? null
          : EntryDateMapper.toDate(lastEntryDate),
    );
  }
}
