part of '../router.dart';

StatefulShellRoute _shellRoutes() {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return NavigationShell(statefulNavigationShell: navigationShell);
    },
    branches: [
      _tab(Routes.home, const HomePage()),
      _tab(Routes.dukans, const PartyListPage(type: PartyType.dukan)),
      _tab(Routes.farms, const PartyListPage(type: PartyType.farm)),
      _tab(Routes.settings, const SettingsPage()),
    ],
  );
}

StatefulShellBranch _tab(Routes route, Widget page) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: route.path,
        name: route.name,
        pageBuilder: (context, state) => MaterialPage(child: page),
      ),
    ],
  );
}
