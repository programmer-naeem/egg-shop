import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/base/unit.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../../domain/failures/business_failure.dart';

part 'ledger_actions_provider.g.dart';

enum LedgerAction { messageSent, called, entryDeleted, partyDeleted }

/// The buttons on the account page and the statement page. Holds the last
/// action that worked.
@riverpod
class LedgerActions extends _$LedgerActions {
  @override
  AsyncValue<LedgerAction?> build() => const AsyncValue.data(null);

  /// The owner's shop name, for the top of a message.
  String get shopName => ref.read(getShopNameUseCaseProvider).call();

  Future<void> sendMessage(PartyEntity party, String message) {
    return _run(
      LedgerAction.messageSent,
      () => ref
          .read(sendWhatsAppMessageUseCaseProvider)
          .call(party: party, message: message),
    );
  }

  Future<void> callParty(PartyEntity party) {
    return _run(
      LedgerAction.called,
      () => ref.read(callPartyUseCaseProvider).call(party),
    );
  }

  Future<void> deleteEntry(String entryId) {
    return _run(
      LedgerAction.entryDeleted,
      () => ref.read(deleteLedgerEntryUseCaseProvider).call(entryId),
    );
  }

  Future<void> deleteParty(String partyId) {
    return _run(
      LedgerAction.partyDeleted,
      () => ref.read(deletePartyUseCaseProvider).call(partyId),
    );
  }

  Future<void> _run(
    LedgerAction action,
    Future<Result<Unit, BusinessFailure>> Function() operation,
  ) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();

    final result = await operation();
    if (!ref.mounted) return;

    state = switch (result) {
      Success() => AsyncValue.data(action),
      Error(:final error) => AsyncValue.error(error, StackTrace.current),
    };
  }
}
