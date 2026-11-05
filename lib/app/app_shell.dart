import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../data/models/daily_engagement.dart';
import '../shared/state/demo_state.dart';
import '../shared/widgets/app_bottom_nav.dart';
import '../shared/widgets/contextual_loko_launcher.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.uri, required this.child, super.key});

  final Uri uri;
  final Widget child;

  String get location => uri.path;

  AssistantEntryContext get _assistantSource {
    final sourceName = uri.queryParameters['source'];
    return AssistantEntryContext.values.firstWhere(
      (value) => value.name == sourceName,
      orElse: () => AssistantEntryContext.home,
    );
  }

  int get _selectedIndex {
    if (location == AppRoutes.homePath) return 0;
    if (location == AppRoutes.assistantPath) {
      return switch (_assistantSource) {
        AssistantEntryContext.home => 0,
        AssistantEntryContext.liveJourney => 1,
        AssistantEntryContext.tickets => 2,
        AssistantEntryContext.jelajah => 3,
      };
    }
    if (location == AppRoutes.liveJourneyPath) return 1;
    if (location == AppRoutes.ticketsPath) return 2;
    if (location == AppRoutes.jelajahPath) return 3;
    if (location == AppRoutes.accountPath) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assistantContext = switch (location) {
      AppRoutes.homePath => AssistantEntryContext.home,
      AppRoutes.ticketsPath => AssistantEntryContext.tickets,
      AppRoutes.liveJourneyPath => AssistantEntryContext.liveJourney,
      AppRoutes.jelajahPath => AssistantEntryContext.jelajah,
      _ => null,
    };
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: child,
      floatingActionButton: assistantContext == null || keyboardVisible
          ? null
          : ContextualLokoLauncher(
              key: ValueKey(assistantContext),
              label: switch (assistantContext) {
                AssistantEntryContext.home => 'Tanya Loko',
                AssistantEntryContext.tickets => 'Tanya tiketmu',
                AssistantEntryContext.liveJourney => 'Bantu perjalanan',
                AssistantEntryContext.jelajah => 'Cari misi',
              },
              minimumExpandedWidth: switch (assistantContext) {
                AssistantEntryContext.home => 176,
                AssistantEntryContext.tickets => 196,
                AssistantEntryContext.liveJourney => 220,
                AssistantEntryContext.jelajah => 164,
              },
              onPressed: () {
                ref
                    .read(demoControllerProvider.notifier)
                    .recordLokoOpened(assistantContext);
                context.push(
                  AppRoutes.assistantLocation(assistantContext.name),
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          final path = switch (index) {
            0 => AppRoutes.homePath,
            1 => AppRoutes.liveJourneyPath,
            2 => AppRoutes.ticketsPath,
            3 => AppRoutes.jelajahTodayLocation,
            _ => AppRoutes.accountPath,
          };
          context.go(path);
        },
      ),
    );
  }
}
