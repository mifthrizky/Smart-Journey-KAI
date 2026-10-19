import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('active journey exposes playable Stage choices', (tester) async {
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
    router.go(AppRoutes.jelajahPath);
    await tester.pumpAndSettle();

    expect(find.text('Jelajah Nusantara'), findsOneWidget);
    expect(find.text('427 / 500 KM'), findsOneWidget);

    await tester.tap(find.text('Cities'));
    await tester.pumpAndSettle();
    expect(find.text('Cities discovered'), findsOneWidget);
    expect(find.text('3 cities'), findsOneWidget);

    await tester.tap(find.text('Distance'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Yogyakarta Stage'),
      450,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yogyakarta Stage'));
    await tester.pumpAndSettle();

    expect(find.text('Rail Adventure'), findsOneWidget);
    expect(find.text('Rail Rush'), findsOneWidget);
    expect(
      find.textContaining('Play during your active journey'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed journey keeps Stage game choices available', (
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
    router.go(AppRoutes.jelajahPath);
    await tester.pumpAndSettle();

    expect(find.text('942 / 1000 KM'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Yogyakarta Stage'),
      450,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yogyakarta Stage'));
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
    router.go(AppRoutes.jelajahPath);
    await tester.pumpAndSettle();

    Finder asset(String name) => find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == name,
    );

    expect(
      asset('assets/images/jelajah/badges/java_pathfinder.png'),
      findsWidgets,
    );
    expect(
      asset('assets/images/jelajah/badges/nusantara_master.png'),
      findsOneWidget,
    );
    expect(
      asset('assets/images/jelajah/explore/west_java.png'),
      findsOneWidget,
    );
    expect(
      asset('assets/images/jelajah/explore/mudik_journey.png'),
      findsOneWidget,
    );
    await tester.tap(find.text('West Java Explorer'));
    await tester.pumpAndSettle();
    expect(find.text('CITY COLLECTION'), findsOneWidget);
    expect(find.text('3 of 4 cities'), findsOneWidget);
    Navigator.of(tester.element(find.text('CITY COLLECTION'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Seasonal journeys'), findsOneWidget);
    expect(find.text('12 days remaining'), findsOneWidget);

    await tester.tap(find.text('Hidden'));
    await tester.pumpAndSettle();
    expect(find.text('Hidden stories'), findsOneWidget);
    expect(find.text('Before the city wakes'), findsOneWidget);
    expect(asset('assets/images/jelajah/explore/hidden.png'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active journey Stage opens Rail Rush dashboard', (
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
    router.go(AppRoutes.jelajahPath);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yogyakarta Stage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rail Rush'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.puzzleJalurPath);
    expect(tester.takeException(), isNull);
  });
}
