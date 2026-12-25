import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/day_book_entity.dart';
import '../entities/ledger_entry_entity.dart';
import '../entities/money.dart';
import '../entities/party_ledger_entity.dart';
import '../failures/business_failure.dart';

abstract interface class LedgerRepository {
  /// The whole account of a party. Null once the party is deleted.
  Stream<PartyLedgerEntity?> watchLedger(String partyId);

  Stream<DayBookEntity> watchDayBook(DateTime date);

  /// Adds a trade, or changes the one with [id]. Returns its id.
  Future<Result<String, BusinessFailure>> saveTrade({
    required String? id,
    required String partyId,
    required DateTime date,
    required EggType eggType,
    required int quantity,
    required Money unitPrice,
    required Money paid,
  });

  /// Adds a payment, or changes the one with [id]. Returns its id.
  Future<Result<String, BusinessFailure>> savePayment({
    required String? id,
    required String partyId,
    required DateTime date,
    required Money amount,
  });

  Future<Result<Unit, BusinessFailure>> deleteEntry(String id);
}
