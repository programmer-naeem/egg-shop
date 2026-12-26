import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../application_state/startup_provider/startup_provider.dart';
import '../routes.dart';

part 'router_state_provider.g.dart';

/// The gate destination the router enforces: splash while startup is
/// pending or failed, then home.
///
/// A pure derivation on purpose. New inputs (a sign-in, a force-update
/// flag) compose here as another early return, without touching the router.
@Riverpod(keepAlive: true)
Routes routerState(Ref ref) {
  final startup = ref.watch(startupProvider);

  return startup.isLoading || startup.hasError ? .splash : .home;
}
