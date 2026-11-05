import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('active journey exposes inline playable game hub', (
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
    router.go(AppRoutes.jelajahExploreLocation);
    await tester.pumpAndSettle();

    expect(find.text('Jelajah Nusantara'), findsOneWidget);
    expect(find.text('427 / 500 KM'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('explore-category-nav')),
        matching: find.byType(ChoiceChip),
      ),
      findsNWidgets(4),
    );

    await tester.tap(find.text('Cities'));
    await tester.pumpAndSettle();
    expect(find.text('Cities discovered'), findsOneWidget);
    expect(find.text('3 cities'), findsOneWidget);

    await tester.tap(find.text('Distance'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Game Perjalanan'),
      450,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('game-journey-hub')), findsOneWidget);
    expect(find.byKey(const Key('game-hub-rail-adventure')), findsOneWidget);
    expect(find.byKey(const Key('game-hub-rail-rush')), findsOneWidget);
    expect(find.text('Rail Adventure'), findsOneWidget);
    expect(find.text('Rail Rush'), findsOneWidget);
    expect(find.textContaining('menuju Cirebon'), findsOneWidget);
    expect(find.textContaining('tickets'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed journey keeps inline game choices available', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    router.go(AppRoutes.jelajahExploreLocation);
    await tester.pumpAndSettle();

    expect(find.text('942 / 1000 KM'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Game Perjalanan'),
      450,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Rail Adventure'), findsOneWidget);
    expect(find.text('Rail Rush'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('concept B assets, tabs, and premium detail sheets are wired', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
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
    router.go(AppRoutes.jelajahExploreLocation);
    await tester.pumpAndSettle();

    Finder asset(String name) => find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == name,
    );

    expect(
      asset('assets/images/jelajah/badges/java_pathfinder.webp'),
      findsWidgets,
    );
    expect(
      asset('assets/images/jelajah/badges/nusantara_master.webp'),
      findsOneWidget,
    );
    expect(
      asset('assets/images/jelajah/explore/west_java.webp'),
      findsOneWidget,
    );
    expect(
      asset('assets/images/jelajah/explore/mudik_journey.webp'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('West Java Explorer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('West Java Explorer'));
    await tester.pumpAndSettle();
    expect(find.text('CITY COLLECTION'), findsOneWidget);
    expect(find.text('3 of 4 cities'), findsOneWidget);
    Navigator.of(tester.element(find.text('CITY COLLECTION'))).pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Events'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Seasonal journeys'), findsOneWidget);
    expect(find.textContaining('12 days remaining'), findsOneWidget);

    await tester.ensureVisible(find.text('Hidden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hidden'));
    await tester.pumpAndSettle();
    expect(find.text('Hidden stories'), findsOneWidget);
    expect(find.text('Before the city wakes'), findsOneWidget);
    expect(asset('assets/images/jelajah/explore/hidden.webp'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mudik Journey challenge starts and reports live objectives', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    router.go(AppRoutes.jelajahExploreLocation);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.byKey(const Key('explore-category-events')),
    );
    await tester.tap(find.byKey(const Key('explore-category-events')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Mudik Journey').last);
    await tester.tap(find.text('Mudik Journey').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('0 / 3 objective selesai'), findsOneWidget);
    await tester.tap(find.byKey(const Key('start-mudik-journey')));
    await tester.pumpAndSettle();

    expect(find.text('1 / 3 objective selesai'), findsOneWidget);
    expect(find.text('Challenge sedang berjalan'), findsOneWidget);
    expect(container.read(demoControllerProvider).mudikJourneyProgress, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active journey hub opens Rail Rush dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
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
    router.go(AppRoutes.jelajahExploreLocation);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('game-hub-rail-rush')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('game-hub-rail-rush')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.puzzleJalurPath);
    expect(tester.takeException(), isNull);
  });
}
