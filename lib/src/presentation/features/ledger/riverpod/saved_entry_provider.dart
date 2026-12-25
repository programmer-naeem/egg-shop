import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/ledger_entry_entity.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/failures/business_failure.dart';

part 'saved_entry_provider.g.dart';

/// Saves the trade form or the payment form. Holds the entry's id once it
/// is saved.
@riverpod
class SavedEntry extends _$SavedEntry {
  @override
  AsyncValue<String?> build() => const AsyncValue.data(null);

  Future<void> saveTrade({
    required String? id,
    required String partyId,
    required DateTime date,
    required EggType eggType,
    required int quantity,
    required Money unitPrice,
    required Money paid,
  }) {
    return _save(
      () => ref
          .read(saveTradeUseCaseProvider)
          .call(
            id: id,
            partyId: partyId,
            date: date,
            eggType: eggType,
            quantity: quantity,
            unitPrice: unitPrice,
            paid: paid,
          ),
    );
  }

  Future<void> savePayment({
    required String? id,
    required String partyId,
    required DateTime date,
    required Money amount,
  }) {
    return _save(
      () => ref
          .read(savePaymentUseCaseProvider)
          .call(id: id, partyId: partyId, date: date, amount: amount),
    );
  }

  Future<void> _save(
    Future<Result<String, BusinessFailure>> Function() write,
  ) async {
    // WHY: a second tap while saving would write the sale twice.
    if (state.isLoading) return;
    state = const AsyncValue.loading();

    final result = await write();
    if (!ref.mounted) return;

    state = switch (result) {
      Success(:final data) => AsyncValue.data(data),
      Error(:final error) => AsyncValue.error(error, StackTrace.current),
    };
  }
}
