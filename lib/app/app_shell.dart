import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../shared/widgets/app_bottom_nav.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  int get _selectedIndex {
    if (location == AppRoutes.homePath) return 0;
    if (location == AppRoutes.assistantPath ||
        location == AppRoutes.liveJourneyPath) {
      return 1;
    }
    if (location == AppRoutes.ticketsPath) return 2;
    if (location == AppRoutes.jelajahPath) return 3;
    if (location == AppRoutes.accountPath) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          final path = switch (index) {
            0 => AppRoutes.homePath,
            1 => AppRoutes.liveJourneyPath,
            2 => AppRoutes.ticketsPath,
            3 => AppRoutes.jelajahPath,
            _ => AppRoutes.accountPath,
          };
          context.go(path);
        },
      ),
    );
  }
}
