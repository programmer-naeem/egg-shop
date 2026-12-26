import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/party_ledger_entity.dart';

part 'party_ledger_provider.g.dart';

/// The whole account of one party. Null once the party is deleted.
@riverpod
Stream<PartyLedgerEntity?> partyLedger(Ref ref, String partyId) {
  return ref.watch(watchPartyLedgerUseCaseProvider).call(partyId);
}
