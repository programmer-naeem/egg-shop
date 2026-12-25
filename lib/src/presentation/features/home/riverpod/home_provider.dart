import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/backup_entity.dart';
import '../../../../domain/entities/day_book_entity.dart';
import '../../../../domain/entities/party_account_entity.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../core/application_state/today_provider/today_provider.dart';

part 'home_provider.g.dart';

/// What happened today, with every party.
@riverpod
Stream<DayBookEntity> todayBook(Ref ref) {
  return ref.watch(watchDayBookUseCaseProvider).call(ref.watch(todayProvider));
}

/// The parties behind the due totals and the quick actions.
@riverpod
Stream<List<PartyAccountEntity>> homeAccounts(Ref ref, PartyType type) {
  return ref.watch(watchPartyAccountsUseCaseProvider).call(type);
}

@riverpod
Stream<BackupStatusEntity> homeBackupStatus(Ref ref) {
  return ref.watch(watchBackupStatusUseCaseProvider).call();
}
