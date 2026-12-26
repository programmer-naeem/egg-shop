part of '../dependency_injection.dart';

@riverpod
WatchPartyAccountsUseCase watchPartyAccountsUseCase(Ref ref) {
  return WatchPartyAccountsUseCase(ref.watch(partyRepositoryProvider));
}

@riverpod
GetPartyUseCase getPartyUseCase(Ref ref) {
  return GetPartyUseCase(ref.watch(partyRepositoryProvider));
}

@riverpod
SavePartyUseCase savePartyUseCase(Ref ref) {
  return SavePartyUseCase(ref.watch(partyRepositoryProvider));
}

@riverpod
DeletePartyUseCase deletePartyUseCase(Ref ref) {
  return DeletePartyUseCase(ref.watch(partyRepositoryProvider));
}

@riverpod
WatchPartyLedgerUseCase watchPartyLedgerUseCase(Ref ref) {
  return WatchPartyLedgerUseCase(ref.watch(ledgerRepositoryProvider));
}

@riverpod
WatchDayBookUseCase watchDayBookUseCase(Ref ref) {
  return WatchDayBookUseCase(ref.watch(ledgerRepositoryProvider));
}

@riverpod
SaveTradeUseCase saveTradeUseCase(Ref ref) {
  return SaveTradeUseCase(ref.watch(ledgerRepositoryProvider));
}

@riverpod
SavePaymentUseCase savePaymentUseCase(Ref ref) {
  return SavePaymentUseCase(ref.watch(ledgerRepositoryProvider));
}

@riverpod
DeleteLedgerEntryUseCase deleteLedgerEntryUseCase(Ref ref) {
  return DeleteLedgerEntryUseCase(ref.watch(ledgerRepositoryProvider));
}

@riverpod
WatchBackupStatusUseCase watchBackupStatusUseCase(Ref ref) {
  return WatchBackupStatusUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
SaveBackupFileUseCase saveBackupFileUseCase(Ref ref) {
  return SaveBackupFileUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
ShareBackupFileUseCase shareBackupFileUseCase(Ref ref) {
  return ShareBackupFileUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
ImportBackupFileUseCase importBackupFileUseCase(Ref ref) {
  return ImportBackupFileUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
SyncWithDriveUseCase syncWithDriveUseCase(Ref ref) {
  return SyncWithDriveUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
AutoSyncWithDriveUseCase autoSyncWithDriveUseCase(Ref ref) {
  return AutoSyncWithDriveUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
DisconnectDriveUseCase disconnectDriveUseCase(Ref ref) {
  return DisconnectDriveUseCase(ref.watch(backupRepositoryProvider));
}

@riverpod
SendWhatsAppMessageUseCase sendWhatsAppMessageUseCase(Ref ref) {
  return SendWhatsAppMessageUseCase(ref.watch(contactRepositoryProvider));
}

@riverpod
CallPartyUseCase callPartyUseCase(Ref ref) {
  return CallPartyUseCase(ref.watch(contactRepositoryProvider));
}

@riverpod
GetShopNameUseCase getShopNameUseCase(Ref ref) {
  return GetShopNameUseCase(ref.watch(shopRepositoryProvider));
}

@riverpod
SetShopNameUseCase setShopNameUseCase(Ref ref) {
  return SetShopNameUseCase(ref.watch(shopRepositoryProvider));
}

@riverpod
GetCurrentLocaleUseCase getCurrentLocaleUseCase(Ref ref) {
  return GetCurrentLocaleUseCase(ref.watch(localeRepositoryProvider));
}

@riverpod
SetCurrentLocaleUseCase setCurrentLocaleUseCase(Ref ref) {
  return SetCurrentLocaleUseCase(ref.watch(localeRepositoryProvider));
}
