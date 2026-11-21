import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../data/models/daily_engagement.dart';
import '../features/achievement/presentation/achievement_screen.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/assistant/presentation/journey_assistant_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/jelajah/presentation/jelajah_screen.dart';
import '../features/live_journey/presentation/live_journey_screen.dart';
import '../features/puzzle_jalur/presentation/puzzle_jalur_screen.dart';
import '../features/rewards/presentation/rewards_screen.dart';
import '../features/tickets/presentation/my_tickets_screen.dart';
import '../features/train_runner/presentation/train_runner_screen.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appInitialLocationProvider = Provider<String?>((_) => null);

final appRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(appInitialLocationProvider);
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    overridePlatformDefaultLocation: initialLocation != null,
    errorBuilder: (_, state) => _BrandedRouteError(location: state.uri),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.homePath),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(uri: state.uri, child: child);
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
            builder: (_, state) {
              final sourceName = state.uri.queryParameters['source'];
              final source = AssistantEntryContext.values.firstWhere(
                (value) => value.name == sourceName,
                orElse: () => AssistantEntryContext.home,
              );
              return JourneyAssistantScreen(entryContext: source);
            },
          ),
          GoRoute(
            name: AppRoutes.liveJourneyName,
            path: AppRoutes.liveJourneyPath,
            builder: (_, _) => const LiveJourneyScreen(),
          ),
          GoRoute(
            name: AppRoutes.ticketsName,
            path: AppRoutes.ticketsPath,
            builder: (_, _) => const MyTicketsScreen(),
          ),
          GoRoute(
            name: AppRoutes.jelajahName,
            path: AppRoutes.jelajahPath,
            builder: (_, state) {
              final sectionName = state.uri.queryParameters['section'];
              final section = JelajahSection.values.firstWhere(
                (value) => value.name == sectionName,
                orElse: () => JelajahSection.today,
              );
              return JelajahScreen(section: section);
            },
          ),
          GoRoute(
            name: AppRoutes.accountName,
            path: AppRoutes.accountPath,
            builder: (_, _) => const AccountScreen(),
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
        name: AppRoutes.rewardsName,
        path: AppRoutes.rewardsPath,
        builder: (_, _) => const RewardsScreen(),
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

class _BrandedRouteError extends StatelessWidget {
  const _BrandedRouteError({required this.location});

  final Uri location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('branded-route-error'),
      backgroundColor: const Color(0xFFF6F7FC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5C31D6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.explore_off_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Halaman tidak ditemukan',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF172B66),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rute ${location.path} tidak tersedia dalam prototype ini.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF66738C),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('route-error-home-action'),
                      onPressed: () => context.go(AppRoutes.homePath),
                      icon: const Icon(Icons.home_rounded),
                      label: const Text('Kembali ke Home'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
