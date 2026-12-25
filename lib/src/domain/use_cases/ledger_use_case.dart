import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/day_book_entity.dart';
import '../entities/ledger_entry_entity.dart';
import '../entities/money.dart';
import '../entities/party_ledger_entity.dart';
import '../failures/business_failure.dart';
import '../repositories/ledger_repository.dart';

final class WatchPartyLedgerUseCase {
  WatchPartyLedgerUseCase(this.repository);

  final LedgerRepository repository;

  Stream<PartyLedgerEntity?> call(String partyId) {
    return repository.watchLedger(partyId);
  }
}

final class WatchDayBookUseCase {
  WatchDayBookUseCase(this.repository);

  final LedgerRepository repository;

  Stream<DayBookEntity> call(DateTime date) => repository.watchDayBook(date);
}

final class SaveTradeUseCase {
  SaveTradeUseCase(this.repository);

  final LedgerRepository repository;

  /// [paid] may be more than the bill: the rest goes toward an older due,
  /// or stands as an advance.
  Future<Result<String, BusinessFailure>> call({
    required String? id,
    required String partyId,
    required DateTime date,
    required EggType eggType,
    required int quantity,
    required Money unitPrice,
    required Money paid,
  }) async {
    if (quantity <= 0 || !unitPrice.isPositive || paid.isNegative) {
      return const Error(BusinessFailure.invalidInput());
    }

    return repository.saveTrade(
      id: id,
      partyId: partyId,
      date: date,
      eggType: eggType,
      quantity: quantity,
      unitPrice: unitPrice,
      paid: paid,
    );
  }
}

final class SavePaymentUseCase {
  SavePaymentUseCase(this.repository);

  final LedgerRepository repository;

  Future<Result<String, BusinessFailure>> call({
    required String? id,
    required String partyId,
    required DateTime date,
    required Money amount,
  }) async {
    if (!amount.isPositive) {
      return const Error(BusinessFailure.invalidInput());
    }

    return repository.savePayment(
      id: id,
      partyId: partyId,
      date: date,
      amount: amount,
    );
  }
}

final class DeleteLedgerEntryUseCase {
  DeleteLedgerEntryUseCase(this.repository);

  final LedgerRepository repository;

  Future<Result<Unit, BusinessFailure>> call(String id) {
    return repository.deleteEntry(id);
  }
}
