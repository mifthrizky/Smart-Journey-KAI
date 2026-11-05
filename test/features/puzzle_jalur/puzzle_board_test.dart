import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/domain/puzzle_board.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/domain/rail_rush_progress.dart';

void main() {
  group('Rail Rush rotation board', () {
    test('rotates bitmasks clockwise and respects board edges', () {
      expect(
        rotateMask(TrackDirection.west.bit | TrackDirection.south.bit),
        TrackDirection.north.bit | TrackDirection.west.bit,
      );
      expect(getNeighbor(0, TrackDirection.north), isNull);
      expect(getNeighbor(0, TrackDirection.west), isNull);
      expect(getNeighbor(0, TrackDirection.east), 1);
      expect(getNeighbor(0, TrackDirection.south), 4);
    });

    test('all five authored target routes connect reciprocally', () {
      expect(railRushLevels, hasLength(5));
      for (final level in railRushLevels) {
        expect(validateRoute(level.baseBoard), level.path, reason: level.city);
      }
    });

    test(
      'seeded boards are deterministic, unsolved, and meaningfully rotated',
      () {
        for (final level in railRushLevels) {
          for (var seed = 1; seed <= 100; seed++) {
            final first = generateInitialRotations(level, seed);
            final second = generateInitialRotations(level, seed);
            expect(
              first.map((tile) => tile.rotation),
              second.map((tile) => tile.rotation),
            );
            expect(validateRoute(first), isNull);
            expect(minimumRotationMoves(first, level), greaterThan(0));
            expect(
              level.path.where((index) => !first[index].isCorrect).length,
              greaterThanOrEqualTo(3),
            );
          }
        }
      },
    );

    test('route rejects a one-way mismatch and reports broken tiles', () {
      final level = railRushLevels.first;
      final board = List<RailRushTile>.of(level.baseBoard);
      board[1] = board[1].withRotation(board[1].rotation + 1);
      expect(validateRoute(board), isNull);
      expect(findBrokenTiles(board, level), contains(1));
      final analysis = analyzeRoute(board);
      expect(analysis.isValid, isFalse);
      expect(analysis.reachableTiles, contains(0));
      expect(analysis.brokenEdges, isNotEmpty);
      expect(analysis.brokenTileIndices, contains(1));
    });

    test('route analysis exposes a complete path without broken edges', () {
      final level = railRushLevels.last;
      final analysis = analyzeRoute(level.baseBoard);
      expect(analysis.isValid, isTrue);
      expect(analysis.finalPath, level.path);
      expect(analysis.reachableTiles, containsAll(level.path));
      expect(analysis.brokenEdges, isEmpty);
      expect(level.sceneAsset, contains('level_5_scene.webp'));
    });

    test('hint is limited to three and never rotates a tile', () {
      final board = RailRushBoardState.seeded(railRushLevels.first, 42);
      final rotations = board.tiles.map((tile) => tile.rotation).toList();
      expect(board.useHint(), isNotNull);
      expect(board.useHint(), isNotNull);
      expect(board.useHint(), isNotNull);
      expect(board.useHint(), isNull);
      expect(board.tiles.map((tile) => tile.rotation), rotations);
      expect(board.hintsUsed, 3);
    });

    test(
      'performance applies combo, time, and hint penalty to fixed tiers',
      () {
        final top = calculatePerformance(
          moves: 5,
          minimumMoves: 5,
          remainingSeconds: 60,
          maxCombo: 1,
          hintsUsed: 0,
        );
        final low = calculatePerformance(
          moves: 20,
          minimumMoves: 5,
          remainingSeconds: 10,
          maxCombo: 1,
          hintsUsed: 3,
        );
        expect((top.stars, top.points), (3, 80));
        expect((low.stars, low.points), (1, 30));
      },
    );

    test('daily seed is UTC-date stable', () {
      expect(
        dailySeedUtc(DateTime.parse('2026-10-18T23:59:59Z')),
        '2026-10-18',
      );
      expect(
        hashSeed('2026-10-18|rail-rush'),
        hashSeed('2026-10-18|rail-rush'),
      );
    });

    test('progress JSON is version-safe and malformed values use defaults', () {
      const progress = RailRushProgress(
        highestUnlockedLevel: 4,
        completedLevelIds: {1, 2, 3},
        bestScores: {1: 88},
        badgeUnlocked: true,
        dailyStreak: 3,
        tutorialSeen: true,
      );
      final restored = RailRushProgress.fromJson(progress.toJson());
      expect(restored.highestUnlockedLevel, 4);
      expect(restored.completedLevelIds, {1, 2, 3});
      expect(restored.bestScores[1], 88);
      expect(restored.badgeUnlocked, isTrue);
      expect(restored.dailyStreak, 3);
      expect(restored.tutorialSeen, isTrue);

      final malformed = RailRushProgress.fromJson({'highestUnlockedLevel': 99});
      expect(malformed.highestUnlockedLevel, 5);
      expect(RailRushProgress.fromJson('broken').highestUnlockedLevel, 1);
      expect(RailRushProgress.fromJson({'version': 1}).tutorialSeen, isFalse);
    });
  });
}
