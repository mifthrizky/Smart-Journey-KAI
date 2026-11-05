import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  testWidgets('achievement opens the unified rewards wallet', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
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
    router.go(AppRoutes.achievementPath);
    await tester.pumpAndSettle();

    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(find.text('Yogyakarta Explorer'), findsOneWidget);
    expect(find.text('942 / 1,000 KM'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('LIHAT REWARD SAYA'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('LIHAT REWARD SAYA'));
    await tester.pumpAndSettle();
    expect(find.text('Rewards Wallet'), findsOneWidget);
    expect(find.text('Free Meal Voucher'), findsOneWidget);
    expect(find.text('1.250'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('achievement close returns to updated Jelajah hub', (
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
    router.go(AppRoutes.achievementPath);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tutup achievement'));
    await tester.pumpAndSettle();

    expect(find.text('Every kilometre tells a story'), findsOneWidget);
    expect(find.text('Koleksi Rina'), findsOneWidget);
    expect(find.text('942'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('achievement respects reduced motion', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures.allOn;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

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
    router.go(AppRoutes.achievementPath);
    await tester.pumpAndSettle();

    expect(find.text('ACHIEVEMENT UNLOCKED'), findsOneWidget);
    expect(find.text('+515 KM'), findsOneWidget);
    expect(find.text('942 / 1,000 KM'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });
}
