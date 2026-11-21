import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/app/app.dart';
import 'package:jelajah_nusantara/app/router.dart';
import 'package:jelajah_nusantara/core/constants/app_routes.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  for (final size in [
    const Size(360, 800),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets('Rail Adventure is overflow-free at $size', (tester) async {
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
      router.push(AppRoutes.trainRunnerPath);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('rail-adventure-lobby')), findsOneWidget);
      expect(find.text('Rail Adventure'), findsOneWidget);
      expect(
        find.byKey(const Key('rail-adventure-route-progress')),
        findsOneWidget,
      );
      expect(
        find.text('Capai KM Jelajah, lalu beli skin dengan coin permainan'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rail-skin-pelopor')), findsOneWidget);

      await tester.tap(find.byKey(const Key('rail-skin-argo_swift')));
      await tester.pump();
      expect(
        container.read(demoControllerProvider).selectedRailAdventureSkinId,
        'pelopor',
      );
      expect(find.byKey(const Key('rail-buy-skin-button')), findsOneWidget);
      expect(find.text('BELI SKIN DULU'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('rail-start-button')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('rail-skin-pelopor')));
      await tester.pump();
      expect(find.text('MULAI PERJALANAN'), findsOneWidget);
      await tester.tap(find.byKey(const Key('rail-start-button')));
      await tester.pump();

      expect(find.textContaining('RAIL ADVENTURE'), findsOneWidget);
      expect(find.byKey(const Key('runner-score')), findsOneWidget);
      expect(find.byKey(const Key('runner-ticket-count')), findsOneWidget);
      expect(find.byKey(const Key('runner-mission-strip')), findsOneWidget);
      expect(find.byKey(const Key('runner-jump-button')), findsOneWidget);
      expect(find.byKey(const Key('runner-boost-button')), findsOneWidget);
      expect(find.byKey(const Key('runner-fast-fall-button')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('runner-score'))).data,
        '0',
      );

      if (size.width > 400) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      } else {
        await tester.tap(find.byKey(const Key('runner-jump-button')));
      }
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.byKey(const Key('runner-boost-button')));
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('BOOSTING'), findsOneWidget);

      await tester.tap(find.byKey(const Key('runner-pause-button')));
      await tester.pump();
      expect(find.byKey(const Key('runner-pause-overlay')), findsOneWidget);
      await tester.tap(find.text('Ganti Skin'));
      await tester.pump();
      expect(find.byKey(const Key('rail-adventure-lobby')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('collision records a run and replay keeps selected skin', (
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
    router.push(AppRoutes.trainRunnerPath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('rail-start-button')));

    for (var frame = 0; frame < 120; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('runner-game-loading')).evaluate().isEmpty) {
        break;
      }
    }
    for (var frame = 0; frame < 100; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find
          .byKey(const Key('runner-game-over-overlay'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('runner-game-over-overlay')), findsOneWidget);
    expect(container.read(demoControllerProvider).trainRunnerCompleted, isTrue);
    await tester.tap(find.text('PLAY AGAIN'));
    await tester.pump();
    expect(find.byKey(const Key('runner-game-over-overlay')), findsNothing);
    expect(
      container.read(demoControllerProvider).selectedRailAdventureSkinId,
      'pelopor',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('runner-score'))).data,
      '0',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('eligible skin purchase spends coins and equips the skin', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(demoControllerProvider.notifier);
    controller.completeJourney();
    controller.recordTrainRunnerRun(score: 2500, tickets: 25);
    final router = container.read(appRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const JelajahApp(),
      ),
    );
    router.push(AppRoutes.trainRunnerPath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('rail-skin-argo_swift')));
    await tester.pump();
    expect(find.text('700 KM diperlukan  ·  20 coin'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-buy-skin-button')));
    await tester.pump();

    final state = container.read(demoControllerProvider);
    expect(state.selectedRailAdventureSkinId, 'argo_swift');
    expect(state.unlockedRailAdventureSkinIds, contains('argo_swift'));
    expect(state.railAdventureCoins, 5);
    expect(find.text('CC206 Black berhasil dibeli'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
