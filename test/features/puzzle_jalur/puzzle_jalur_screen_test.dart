import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/domain/puzzle_board.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/presentation/puzzle_jalur_screen.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  for (final size in [
    const Size(360, 800),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets(
      'Rail Rush dashboard fits ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: PuzzleJalurScreen())),
        );
        await tester.pump();
        expect(find.text('Rail Rush'), findsOneWidget);
        expect(
          find.byKey(const Key('rail-rush-dashboard-scroll')),
          findsOneWidget,
        );
        expect(find.text('LEVEL 05 · YOGYAKARTA'), findsOneWidget);
        expect(find.byKey(const Key('rail-rush-start-button')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('game starts timer on first rotation and limits hints', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 844));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PuzzleJalurScreen())),
    );
    await tester.tap(find.byKey(const Key('rail-rush-start-button')));
    await tester.pumpAndSettle();
    expect(find.text('Putar ubin, lalu sambungkan jalur'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-rush-tile-0')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('RUSH DIMULAI', findRichText: true), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('rail-rush-hint-button')));
      await tester.pump();
    }
    expect(find.text('0'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game board is overflow-free at 360x800', (tester) async {
    await _setViewport(tester, const Size(360, 800));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PuzzleJalurScreen())),
    );
    await tester.tap(find.byKey(const Key('rail-rush-start-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rail-rush-game')), findsOneWidget);
    expect(find.byKey(const Key('rail-rush-tile-15')), findsOneWidget);
    expect(find.byKey(const Key('rail-rush-run-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('level one can be solved and unlocks level two', (tester) async {
    await _setViewport(tester, const Size(430, 932));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PuzzleJalurScreen()),
      ),
    );
    await tester.tap(find.byKey(const Key('rail-rush-start-button')));
    await tester.pumpAndSettle();

    final seeded = RailRushBoardState.seeded(
      railRushLevels.first,
      hashSeed('campaign|1|0'),
    );
    for (final index in railRushLevels.first.path) {
      final turns =
          (seeded.tiles[index].solutionRotation -
              seeded.tiles[index].rotation +
              4) %
          4;
      for (var i = 0; i < turns; i++) {
        await tester.tap(find.byKey(Key('rail-rush-tile-$index')));
        await tester.pump(const Duration(milliseconds: 30));
      }
    }
    expect(find.text('Jalur siap — jalankan kereta'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-rush-run-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump();
    expect(find.text('Tiba di Jakarta'), findsOneWidget);
    expect(
      container.read(demoControllerProvider).railRushHighestUnlockedLevel,
      2,
    );
    expect(
      container.read(demoControllerProvider).railRushStationStampIds,
      contains(1),
    );
  });

  testWidgets('Daily Rail opens from dashboard with daily toolbar', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 844));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PuzzleJalurScreen())),
    );
    await tester.drag(
      find.byKey(const Key('rail-rush-dashboard-scroll')),
      const Offset(0, -650),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rail-rush-daily-button')));
    await tester.pumpAndSettle();
    expect(find.text('DAILY'), findsWidgets);
    expect(find.byKey(const Key('rail-rush-game')), findsOneWidget);
  });

  test(
    'campaign best results, Level 5 reward, and daily streak are idempotent',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);
      controller.recordRailRushLevel(
        levelId: 1,
        stars: 2,
        moves: 8,
        score: 61,
        hintsUsed: 0,
      );
      controller.recordRailRushLevel(
        levelId: 1,
        stars: 1,
        moves: 12,
        score: 35,
        hintsUsed: 2,
      );
      controller.recordRailRushLevel(
        levelId: 5,
        stars: 3,
        moves: 10,
        score: 90,
        hintsUsed: 0,
      );
      controller.recordRailRushLevel(
        levelId: 5,
        stars: 3,
        moves: 10,
        score: 90,
        hintsUsed: 0,
      );
      controller.recordRailRushLevel(
        levelId: 3,
        stars: 2,
        moves: 9,
        score: 70,
        hintsUsed: 0,
        isDaily: true,
        dateUtc: '2026-10-18',
      );
      controller.recordRailRushLevel(
        levelId: 3,
        stars: 2,
        moves: 9,
        score: 70,
        hintsUsed: 0,
        isDaily: true,
        dateUtc: '2026-10-18',
      );
      final state = container.read(demoControllerProvider);
      expect(state.railRushBestStars[1], 2);
      expect(state.railRushBestMoves[1], 8);
      expect(state.railRushBestScores[1], 61);
      expect(state.railRushBadgeUnlocked, isTrue);
      expect(state.puzzleJalurCompleted, isTrue);
      expect(state.jelajahGamePoints, 50);
      expect(state.railRushDailyStreak, 1);
    },
  );
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
