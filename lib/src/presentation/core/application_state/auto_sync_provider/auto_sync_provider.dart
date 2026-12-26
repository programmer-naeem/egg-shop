import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/logger/log.dart';

part 'auto_sync_provider.g.dart';

/// The backup scheduler. While the app is open it looks every quarter of an
/// hour, and `AppLifecycle` asks for a look whenever the app opens. The use
/// case decides whether a sync is due.
@Riverpod(keepAlive: true)
class AutoSync extends _$AutoSync {
  static const _interval = Duration(minutes: 15);

  @override
  void build() {
    final timer = Timer.periodic(_interval, (_) => syncIfDue());
    ref.onDispose(timer.cancel);
  }

  /// Quiet on failure: being offline is normal here, and the next look
  /// tries again. The settings page shows when the last sync was.
  Future<void> syncIfDue() async {
    final now = ref.read(clockProvider)();
    final result = await ref.read(autoSyncWithDriveUseCaseProvider).call(now);

    if (result case Error(:final error)) {
      Log.warning('Scheduled sync did not run: ${error.runtimeType}');
    }
  }
}
