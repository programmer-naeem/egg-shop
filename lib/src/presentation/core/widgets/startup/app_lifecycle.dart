import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application_state/auto_sync_provider/auto_sync_provider.dart';
import '../../application_state/today_provider/today_provider.dart';

/// Does what must happen each time the app opens or comes back: starts the
/// right day and gives the backup scheduler a turn.
class AppLifecycle extends ConsumerStatefulWidget {
  const AppLifecycle({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLifecycle> createState() => _AppLifecycleState();
}

class _AppLifecycleState extends ConsumerState<AppLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _onResume);
    unawaited(ref.read(autoSyncProvider.notifier).syncIfDue());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  void _onResume() {
    ref.invalidate(todayProvider);
    unawaited(ref.read(autoSyncProvider.notifier).syncIfDue());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
