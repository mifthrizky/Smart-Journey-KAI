import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/data/models/daily_engagement.dart';
import 'package:jelajah_nusantara/features/jelajah/presentation/jelajah_screen.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('Hari Ini uses a shaped skeleton before missions initialize', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: JelajahScreen(section: JelajahSection.today)),
        ),
      ),
    );

    expect(find.byKey(const Key('daily-mission-skeleton')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Hari Ini supports check-in and lifecycle missions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.jelajahTodayLocation);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-passport-card')), findsOneWidget);
    expect(find.text('Misi hari ini'), findsOneWidget);
    expect(find.text('Buka Tiket Saya'), findsOneWidget);
    expect(find.text('Tanya Loko'), findsOneWidget);
    expect(find.text('Buka Station Guide'), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-check-in-button')));
    await tester.pumpAndSettle();
    expect(find.text('Sudah check-in hari ini'), findsOneWidget);
    expect(container.read(demoControllerProvider).dailyEngagement.streak, 1);

    await tester.tap(find.byKey(const Key('daily-mission-openTicket')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.ticketsPath);
    expect(
      container
          .read(demoControllerProvider)
          .dailyEngagement
          .completedMissionActions
          .map((action) => action.name),
      contains('openTicket'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jelajah top sections expose Explore and Collection', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(demoControllerProvider.notifier).completeJourney();
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.jelajahTodayLocation);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('jelajah-section-explore')));
    await tester.pumpAndSettle();
    expect(router.state.uri.queryParameters['section'], 'explore');
    expect(find.text('942 / 1000 KM'), findsOneWidget);

    await tester.tap(find.byKey(const Key('jelajah-section-collection')));
    await tester.pumpAndSettle();
    expect(router.state.uri.queryParameters['section'], 'collection');
    expect(find.text('Koleksi Rina'), findsOneWidget);
    expect(find.text('Badge perjalanan'), findsOneWidget);
    expect(find.textContaining('stempel Rail Rush'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
