part of '../dependency_injection.dart';

@Riverpod(keepAlive: true)
CacheService cacheService(Ref ref) {
  return SharedPreferencesService(
    ref.watch(sharedPreferencesProvider).requireValue,
  );
}

/// The app's own server, once there is one. Nothing calls it today.
@Riverpod(keepAlive: true)
RestClient restClientService(Ref ref) {
  return RestClient(ref.watch(networkStackProvider).transport);
}

@Riverpod(keepAlive: true)
LedgerDatabaseService ledgerDatabaseService(Ref ref) {
  final database = LedgerDatabaseService.onDevice();
  ref.onDispose(database.close);

  return database;
}

@Riverpod(keepAlive: true)
BackupFileService backupFileService(Ref ref) => const DeviceBackupFileService();

@Riverpod(keepAlive: true)
ContactService contactService(Ref ref) => const DeviceContactService();

@Riverpod(keepAlive: true)
GoogleAuthService googleAuthService(Ref ref) {
  return DeviceGoogleAuthService(GoogleSignIn.instance);
}

/// WHY a Dio of its own: the network stack above belongs to the app's own
/// server. It would add that server's token, and log the books in debug.
@Riverpod(keepAlive: true)
DriveClient driveClientService(Ref ref) {
  return DriveClient(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: kIsWeb ? null : const Duration(seconds: 60),
      ),
    ),
  );
}
