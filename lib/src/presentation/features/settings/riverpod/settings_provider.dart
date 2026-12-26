import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/backup_entity.dart';
import '../../../../domain/failures/business_failure.dart';

part 'settings_provider.g.dart';

@riverpod
Stream<BackupStatusEntity> backupStatus(Ref ref) {
  return ref.watch(watchBackupStatusUseCaseProvider).call();
}

/// The owner's shop name, and the way to change it.
@riverpod
class ShopName extends _$ShopName {
  @override
  AsyncValue<String> build() {
    return AsyncValue.data(ref.watch(getShopNameUseCaseProvider).call());
  }

  Future<void> save(String name) async {
    final result = await ref.read(setShopNameUseCaseProvider).call(name);
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        ref.invalidateSelf();
      case Error(:final error):
        state = AsyncValue.error(error, StackTrace.current);
    }
  }
}

/// What a backup button finished with.
sealed class BackupOutcome {
  const BackupOutcome();
}

final class DriveSynced extends BackupOutcome {
  const DriveSynced();
}

final class DriveDisconnected extends BackupOutcome {
  const DriveDisconnected();
}

final class BackupFileDelivered extends BackupOutcome {
  const BackupFileDelivered();
}

final class BackupFileImported extends BackupOutcome {
  const BackupFileImported(this.content);

  final ImportedBackup content;
}

/// Which backup button is working.
enum BackupTask { sync, disconnect, saveFile, shareFile, importFile }

/// Runs one backup button at a time. Holds what the last one finished
/// with, or null when the user cancelled it.
@riverpod
class BackupActions extends _$BackupActions {
  /// The button behind the current state.
  BackupTask? get task => _task;
  BackupTask? _task;

  @override
  AsyncValue<BackupOutcome?> build() => const AsyncValue.data(null);

  Future<void> syncWithDrive() {
    return _run(.sync, () async {
      final result = await ref.read(syncWithDriveUseCaseProvider).call();

      return result.to((_) => const DriveSynced());
    });
  }

  Future<void> disconnectDrive() {
    return _run(.disconnect, () async {
      final result = await ref.read(disconnectDriveUseCaseProvider).call();

      return result.to((_) => const DriveDisconnected());
    });
  }

  Future<void> saveFile() {
    return _run(.saveFile, () async {
      final result = await ref.read(saveBackupFileUseCaseProvider).call();

      return result.to(_delivered);
    });
  }

  Future<void> shareFile() {
    return _run(.shareFile, () async {
      final result = await ref.read(shareBackupFileUseCaseProvider).call();

      return result.to(_delivered);
    });
  }

  Future<void> importFile() {
    return _run(.importFile, () async {
      final result = await ref.read(importBackupFileUseCaseProvider).call();

      return result.to(
        (content) => content == null ? null : BackupFileImported(content),
      );
    });
  }

  BackupOutcome? _delivered(bool isDelivered) {
    return isDelivered ? const BackupFileDelivered() : null;
  }

  Future<void> _run(
    BackupTask task,
    Future<Result<BackupOutcome?, BusinessFailure>> Function() operation,
  ) async {
    if (state.isLoading) return;
    _task = task;
    state = const AsyncValue.loading();

    final result = await operation();
    if (!ref.mounted) return;

    state = switch (result) {
      Success(:final data) => AsyncValue.data(data),
      Error(:final error) => AsyncValue.error(error, StackTrace.current),
    };
  }
}

extension<T> on Result<T, BusinessFailure> {
  Result<R, BusinessFailure> to<R>(R Function(T data) convert) {
    return switch (this) {
      Success(:final data) => Success(convert(data)),
      Error(:final error) => Error(error),
    };
  }
}
