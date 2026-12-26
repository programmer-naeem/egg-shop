import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/backup_entity.dart';
import '../failures/business_failure.dart';
import '../repositories/backup_repository.dart';

final class WatchBackupStatusUseCase {
  WatchBackupStatusUseCase(this.repository);

  final BackupRepository repository;

  Stream<BackupStatusEntity> call() => repository.watchStatus();
}

final class SaveBackupFileUseCase {
  SaveBackupFileUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<bool, BusinessFailure>> call() => repository.saveBackupFile();
}

final class ShareBackupFileUseCase {
  ShareBackupFileUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<bool, BusinessFailure>> call() => repository.shareBackupFile();
}

final class ImportBackupFileUseCase {
  ImportBackupFileUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<ImportedBackup?, BusinessFailure>> call() {
    return repository.importBackupFile();
  }
}

final class SyncWithDriveUseCase {
  SyncWithDriveUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<Unit, BusinessFailure>> call() {
    return repository.syncWithDrive(canAskUser: true);
  }
}

/// The scheduler's sync: only when one is due, and never with a sign-in
/// screen the user did not ask for. Returns whether it synced.
final class AutoSyncWithDriveUseCase {
  AutoSyncWithDriveUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<bool, BusinessFailure>> call(DateTime now) async {
    final status = await repository.watchStatus().first;
    if (!status.isAutoSyncDue(now)) return const Success(false);

    return switch (await repository.syncWithDrive(canAskUser: false)) {
      Success() => const Success(true),
      Error(:final error) => Error(error),
    };
  }
}

final class DisconnectDriveUseCase {
  DisconnectDriveUseCase(this.repository);

  final BackupRepository repository;

  Future<Result<Unit, BusinessFailure>> call() => repository.disconnectDrive();
}
