import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  for (final size in const <Size>[
    Size(360, 800),
    Size(390, 844),
    Size(393, 852),
    Size(430, 932),
  ]) {
    testWidgets(
      'Account lifecycle center fits ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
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
        router.go(AppRoutes.accountPath);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('account-header')), findsOneWidget);
        expect(find.text('Explorer Lv.3'), findsOneWidget);
        expect(find.byKey(const Key('account-metrics')), findsOneWidget);
        expect(find.text('Taksaka 84'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Account actions open preferences and copy referral code', (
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
    router.go(AppRoutes.accountPath);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kelola'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('smart-journey-setup-sheet')), findsOneWidget);
    Navigator.of(
      tester.element(find.byKey(const Key('smart-journey-setup-sheet'))),
    ).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('copy-referral-code')),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('copy-referral-code')));
    await tester.pump();
    expect(find.text('Kode RINA-JELAJAH disalin.'), findsOneWidget);
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains('referral_code_copied'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Account reset demo clears progress after confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(demoControllerProvider.notifier);
    controller.completeJourney();
    controller.recordTrainRunnerRun(score: 4200, tickets: 18);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.accountPath);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('account-reset-demo-action')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('account-reset-demo-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reset-demo-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-reset-demo')));
    await tester.pumpAndSettle();

    final state = container.read(demoControllerProvider);
    expect(state.distanceKm, 427);
    expect(state.isJourneyComplete, isFalse);
    expect(state.trainRunnerBestScore, 0);
    expect(state.railAdventureCoins, 0);
    expect(state.engagementEvents, isEmpty);
    expect(router.state.uri.path, AppRoutes.homePath);
    expect(find.text('Demo dikembalikan ke kondisi awal.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
