import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/dependency_injection.dart';

part 'today_provider.g.dart';

/// The current business day. `AppLifecycle` refreshes it when the app
/// comes back, so a phone left open overnight starts the new day.
@Riverpod(keepAlive: true)
DateTime today(Ref ref) {
  final now = ref.watch(clockProvider)();

  return DateTime(now.year, now.month, now.day);
}
