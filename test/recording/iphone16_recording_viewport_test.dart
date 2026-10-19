import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

const _iphone16Viewport = Size(393, 852);

void main() {
  testWidgets('recording mode renders 393x852 inside a 1080x2340 canvas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: JelajahApp(recordingMode: true)),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.text('Good Morning,'));
    expect(MediaQuery.sizeOf(homeContext), _iphone16Viewport);
    final scaffoldRect = tester.getRect(find.byType(Scaffold).first);
    expect(scaffoldRect.width, closeTo(1080, 1));
    expect(scaffoldRect.height, closeTo(2340, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home and Journey Assistant fit the iPhone 16 viewport', (
    tester,
  ) async {
    _setIphone16Viewport(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good Morning,'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Every journey becomes\npart of your story.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    router.go(AppRoutes.assistantPath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Journey Assistant'), findsOneWidget);
    expect(find.byKey(const Key('intro-typing')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Taksaka'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Live Journey sheets and Achievement fit iPhone 16', (
    tester,
  ) async {
    _setIphone16Viewport(tester);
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
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Station Guide'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Purwokerto Station Guide'), findsOneWidget);
    expect(find.text('Notify me before arrival'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Close station guide'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Simulate arrival in Yogyakarta'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Simulate arrival in Yogyakarta'));
    await tester.pumpAndSettle();

    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(find.text('+515 KM'), findsOneWidget);
    expect(find.text('942 / 1,000 KM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Jelajah and both game entries fit iPhone 16', (tester) async {
    _setIphone16Viewport(tester);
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
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yogyakarta Stage'));
    await tester.pumpAndSettle();
    expect(find.text('Rail Adventure'), findsOneWidget);
    expect(find.text('Rail Rush'), findsOneWidget);
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(find.text('Rail Adventure'))).pop();
    await tester.pumpAndSettle();
    router.push(AppRoutes.trainRunnerPath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('rail-adventure-lobby')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-start-button')));
    await tester.pump();
    expect(find.byKey(const Key('runner-jump-button')), findsOneWidget);
    expect(find.byKey(const Key('runner-fast-fall-button')), findsOneWidget);
    expect(find.byKey(const Key('runner-boost-button')), findsOneWidget);
    expect(tester.takeException(), isNull);

    router.go(AppRoutes.puzzleJalurPath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('rail-rush-dashboard')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-rush-start-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rail-rush-game')), findsOneWidget);
    expect(find.byKey(const Key('rail-rush-tile-15')), findsOneWidget);
    expect(find.byKey(const Key('rail-rush-run-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _setIphone16Viewport(WidgetTester tester) {
  tester.view.physicalSize = _iphone16Viewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
