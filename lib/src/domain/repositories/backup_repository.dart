import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/backup_entity.dart';
import '../failures/business_failure.dart';

abstract interface class BackupRepository {
  Stream<BackupStatusEntity> watchStatus();

  /// Saves a backup file where the user chooses. False when they cancel.
  Future<Result<bool, BusinessFailure>> saveBackupFile();

  /// Hands a backup file to another app. False when they cancel.
  Future<Result<bool, BusinessFailure>> shareBackupFile();

  /// Merges a backup file the user picks into the books. Nothing on the
  /// phone is lost: for each record the newer copy wins. Null when they
  /// cancel, [InvalidInput] when the file is not a backup.
  Future<Result<ImportedBackup?, BusinessFailure>> importBackupFile();

  /// Merges the copy in Google Drive into the books, then uploads the
  /// result. With [canAskUser] false it never opens a sign-in screen and
  /// fails with [Unauthenticated] instead.
  Future<Result<Unit, BusinessFailure>> syncWithDrive({
    required bool canAskUser,
  });

  /// Stops syncing. The copy in Drive stays there.
  Future<Result<Unit, BusinessFailure>> disconnectDrive();
}
