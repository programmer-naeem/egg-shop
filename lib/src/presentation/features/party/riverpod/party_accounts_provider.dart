import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/party_account_entity.dart';
import '../../../../domain/entities/party_entity.dart';

part 'party_accounts_provider.g.dart';

@riverpod
Stream<List<PartyAccountEntity>> partyAccounts(Ref ref, PartyType type) {
  return ref.watch(watchPartyAccountsUseCaseProvider).call(type);
}
