import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/entities/party_entity.dart';

part 'party_form_provider.g.dart';

/// The party being changed, to fill the form once.
@riverpod
Future<PartyEntity> editedParty(Ref ref, String partyId) async {
  final result = await ref.watch(getPartyUseCaseProvider).call(partyId);

  return switch (result) {
    Success(:final data) => data,
    Error(:final error) => throw error,
  };
}

/// Saves the party form. Holds the party's id once it is saved.
@riverpod
class SavedParty extends _$SavedParty {
  @override
  AsyncValue<String?> build() => const AsyncValue.data(null);

  Future<void> save({
    required String? id,
    required PartyType type,
    required String name,
    required String phone,
    required String note,
    required Money openingDue,
  }) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();

    final result = await ref
        .read(savePartyUseCaseProvider)
        .call(
          id: id,
          type: type,
          name: name,
          phone: phone,
          note: note,
          openingDue: openingDue,
        );
    if (!ref.mounted) return;

    state = switch (result) {
      Success(:final data) => AsyncValue.data(data),
      Error(:final error) => AsyncValue.error(error, StackTrace.current),
    };
  }
}
