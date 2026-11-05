import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/data/models/loyalty_wallet.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  for (final size in const [
    Size(360, 800),
    Size(390, 844),
    Size(393, 852),
    Size(430, 932),
  ]) {
    testWidgets('wallet is responsive at ${size.width}x${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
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
      router.go(AppRoutes.rewardsPath);
      await tester.pumpAndSettle();

      expect(find.text('Rewards Wallet'), findsOneWidget);
      expect(find.text('Saldo Poin Rail'), findsOneWidget);
      expect(find.text('Free Meal Voucher'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('available voucher can be confirmed and moves to used tab', (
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
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.rewardsPath);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reward-free-meal-voucher')));
    await tester.pumpAndSettle();
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains(EngagementEventNames.rewardViewed),
    );
    expect(
      find.textContaining('tidak terhubung dengan merchant'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('redeem-reward-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-redeem-button')));
    await tester.pumpAndSettle();

    expect(
      container
          .read(demoControllerProvider)
          .loyaltyWallet
          .rewardById('free-meal-voucher')
          ?.status,
      RewardStatus.redeemed,
    );
    expect(
      container
          .read(demoControllerProvider)
          .engagementEvents
          .map((event) => event.name),
      contains(EngagementEventNames.rewardRedeemed),
    );
    await tester.tap(find.byKey(const Key('rewards-tab-redeemed')));
    await tester.pumpAndSettle();
    expect(find.text('Free Meal Voucher'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rail Rush completion appears once in Poin Rail history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(demoControllerProvider.notifier);
    controller.completePuzzleJalur();
    controller.completePuzzleJalur();
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.go(AppRoutes.rewardsPath);
    await tester.pumpAndSettle();

    expect(find.text('1.300'), findsOneWidget);
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Rail Rush selesai'), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
