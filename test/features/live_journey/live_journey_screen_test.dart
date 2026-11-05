import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('Live Journey interactions update deterministic shared state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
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
    router.go(AppRoutes.liveJourneyPath);
    await tester.pumpAndSettle();

    expect(find.text('Live Journey'), findsOneWidget);
    expect(find.text('Tepat waktu'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Notify before arrival'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Notify before arrival'));
    await tester.pumpAndSettle();
    expect(
      container.read(demoControllerProvider).arrivalReminderEnabled,
      isTrue,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Simulate arrival in Yogyakarta'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate arrival in Yogyakarta'));
    await tester.pumpAndSettle();

    final state = container.read(demoControllerProvider);
    expect(state.distanceKm, 942);
    expect(state.isYogyakartaExplorerUnlocked, isTrue);
    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(find.text('Yogyakarta Explorer'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Tutup achievement'));
    await tester.pumpAndSettle();
    router.go(AppRoutes.liveJourneyPath);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Replay Achievement'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Replay Achievement'));
    await tester.pumpAndSettle();

    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(container.read(demoControllerProvider).distanceKm, 942);
    expect(tester.takeException(), isNull);
  });

  testWidgets('station guide animates and shares reminder state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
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
    router.go(AppRoutes.liveJourneyPath);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Station Guide'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Station Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Purwokerto Station Guide'), findsOneWidget);
    expect(find.text('Fasilitas stasiun'), findsOneWidget);
    expect(find.text('Smart Journey personal'), findsOneWidget);
    expect(find.text('Rekomendasi RailFood'), findsOneWidget);
    expect(find.text('Ingatkan sebelum tiba'), findsOneWidget);
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains(EngagementEventNames.stationGuideOpened),
    );

    await tester.scrollUntilVisible(
      find.text('Tambahkan ke perjalanan'),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Tambahkan ke perjalanan'));
    await tester.pumpAndSettle();
    expect(find.text('Ditambahkan ke perjalanan'), findsOneWidget);
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains(EngagementEventNames.partnerOfferAdded),
    );

    await tester.tap(find.text('Ingatkan sebelum tiba'));
    await tester.pumpAndSettle();
    expect(
      container.read(demoControllerProvider).arrivalReminderEnabled,
      isTrue,
    );
    expect(find.text('Pengingat kedatangan aktif'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
