part of '../dependency_injection.dart';

@Riverpod(keepAlive: true)
LocaleRepository localeRepository(Ref ref) {
  return LocaleRepositoryImpl(ref.watch(cacheServiceProvider));
}

@Riverpod(keepAlive: true)
ShopRepository shopRepository(Ref ref) {
  return ShopRepositoryImpl(
    local: ref.watch(cacheServiceProvider),
    crashReporter: ref.watch(crashReporterProvider),
  );
}

@Riverpod(keepAlive: true)
PartyRepository partyRepository(Ref ref) {
  return PartyRepositoryImpl(
    database: ref.watch(ledgerDatabaseServiceProvider),
    now: ref.watch(clockProvider),
    newId: ref.watch(idGeneratorProvider),
    crashReporter: ref.watch(crashReporterProvider),
  );
}

@Riverpod(keepAlive: true)
LedgerRepository ledgerRepository(Ref ref) {
  return LedgerRepositoryImpl(
    database: ref.watch(ledgerDatabaseServiceProvider),
    now: ref.watch(clockProvider),
    newId: ref.watch(idGeneratorProvider),
    crashReporter: ref.watch(crashReporterProvider),
  );
}

@Riverpod(keepAlive: true)
BackupRepository backupRepository(Ref ref) {
  return BackupRepositoryImpl(
    database: ref.watch(ledgerDatabaseServiceProvider),
    files: ref.watch(backupFileServiceProvider),
    googleAuth: ref.watch(googleAuthServiceProvider),
    drive: ref.watch(driveClientServiceProvider),
    now: ref.watch(clockProvider),
    crashReporter: ref.watch(crashReporterProvider),
  );
}

@Riverpod(keepAlive: true)
ContactRepository contactRepository(Ref ref) {
  return ContactRepositoryImpl(
    service: ref.watch(contactServiceProvider),
    crashReporter: ref.watch(crashReporterProvider),
  );
}
