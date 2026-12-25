import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/localization.dart';
import '../../../domain/entities/party_entity.dart';
import '../party_type/party_type_ui.dart';
import 'startup/app_lifecycle.dart';

class NavigationShell extends StatelessWidget {
  const NavigationShell({super.key, required this.statefulNavigationShell});

  final StatefulNavigationShell statefulNavigationShell;

  @override
  Widget build(BuildContext context) {
    return AppLifecycle(
      child: Scaffold(
        body: statefulNavigationShell,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: statefulNavigationShell.currentIndex,
          onTap: statefulNavigationShell.goBranch,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: context.locale.home,
            ),
            for (final type in PartyType.values)
              BottomNavigationBarItem(
                icon: Icon(type.icon),
                label: type.title(context.locale),
              ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings),
              label: context.locale.settings,
            ),
          ],
        ),
      ),
    );
  }
}
