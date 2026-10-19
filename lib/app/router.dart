import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../features/achievement/presentation/achievement_screen.dart';
import '../features/assistant/presentation/journey_assistant_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/jelajah/presentation/jelajah_screen.dart';
import '../features/live_journey/presentation/live_journey_screen.dart';
import '../features/puzzle_jalur/presentation/puzzle_jalur_screen.dart';
import '../features/train_runner/presentation/train_runner_screen.dart';
import '../features/foundation/presentation/foundation_page.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.homePath,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.homePath),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            name: AppRoutes.homeName,
            path: AppRoutes.homePath,
            builder: (_, _) => const HomeScreen(),
          ),
          GoRoute(
            name: AppRoutes.assistantName,
            path: AppRoutes.assistantPath,
            builder: (_, _) => const JourneyAssistantScreen(),
          ),
          GoRoute(
            name: AppRoutes.liveJourneyName,
            path: AppRoutes.liveJourneyPath,
            builder: (_, _) => const LiveJourneyScreen(),
          ),
          GoRoute(
            name: AppRoutes.ticketsName,
            path: AppRoutes.ticketsPath,
            builder: (_, _) => const FoundationPage(
              title: 'My Tickets',
              description:
                  'This destination is outside the current prototype scope.',
              icon: Icons.confirmation_number_outlined,
            ),
          ),
          GoRoute(
            name: AppRoutes.jelajahName,
            path: AppRoutes.jelajahPath,
            builder: (_, _) => const JelajahScreen(),
          ),
          GoRoute(
            name: AppRoutes.accountName,
            path: AppRoutes.accountPath,
            builder: (_, _) => const FoundationPage(
              title: 'Account',
              description:
                  'This destination is outside the current prototype scope.',
              icon: Icons.person_outline_rounded,
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: AppRoutes.achievementName,
        path: AppRoutes.achievementPath,
        builder: (_, _) => const AchievementScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: AppRoutes.trainRunnerName,
        path: AppRoutes.trainRunnerPath,
        builder: (_, _) => const TrainRunnerScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        name: AppRoutes.puzzleJalurName,
        path: AppRoutes.puzzleJalurPath,
        builder: (_, _) => const PuzzleJalurScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
