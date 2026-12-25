import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/extensions/riverpod_extensions.dart';
import '../../../domain/entities/party_entity.dart';
import '../../features/home/view/home_page.dart';
import '../../features/ledger/view/ledger_page.dart';
import '../../features/ledger/view/entry_form_page.dart';
import '../../features/ledger/view/statement_page.dart';
import '../../features/party/view/party_form_page.dart';
import '../../features/party/view/party_list_page.dart';
import '../../features/settings/view/settings_page.dart';
import '../../features/splash/view/splash_page.dart';
import '../widgets/navigation_shell.dart';
import '../widgets/not_found_page.dart';
import '../widgets/startup/startup_widget.dart';
import 'redirect_gate.dart';
import 'router_state/router_state_provider.dart';
import 'routes.dart';

part 'parts/party_routes.dart';
part 'parts/shell_routes.dart';
part 'router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Root');

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  final refresh = ref.asListenable(routerStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    initialLocation: Routes.splash.path,
    redirect: (context, state) =>
        RedirectGate.redirect(state.uri.path, ref.read(routerStateProvider)),
    errorBuilder: (context, state) => NotFoundPage(uri: state.uri),
    routes: [
      GoRoute(
        path: Routes.splash.path,
        name: Routes.splash.name,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: StartupWidget(loading: SplashPage(), loaded: SplashPage()),
        ),
      ),
      _shellRoutes(),
      ..._partyRoutes(),
    ],
  );
}
