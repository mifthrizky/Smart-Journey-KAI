import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/features/train_runner/domain/train_runner_world.dart';

void main() {
  group('TrainRunnerWorld', () {
    test('new and restarted runs begin at zero', () {
      final world = TrainRunnerWorld();

      expect(world.score, 0);
      expect(world.tickets, 0);

      world.update(.05);
      world.restart();
      expect(world.score, 0);
      expect(world.tickets, 0);
      expect(world.tutorialStep, RunnerTutorialStep.jump);
    });

    test('jump follows the forgiving arc and lands deterministically', () {
      final world = TrainRunnerWorld();
      world.entities.clear();

      expect(world.jump(), isTrue);
      expect(world.tutorialStep, RunnerTutorialStep.collect);
      expect(world.playerVelocity, 590);
      expect(world.takeoffGraceRemaining, .1);

      final cues = <RunnerCue>[];
      for (var i = 0; i < 20; i++) {
        cues.addAll(world.update(.05));
      }

      expect(world.playerAltitude, 0);
      expect(world.playerVelocity, 0);
      expect(cues, contains(RunnerCue.landing));
    });

    test('takeoff grace prevents a collision on the first jump frames', () {
      final world = TrainRunnerWorld();
      world.entities
        ..clear()
        ..add(
          RunnerEntity(
            kind: RunnerEntityKind.obstacle,
            x: TrainRunnerWorld.playerX + 14,
          ),
        );

      world.jump();
      expect(world.update(.05), isNot(contains(RunnerCue.collision)));
      expect(world.status, RunnerStatus.running);
      expect(world.update(.05), isNot(contains(RunnerCue.collision)));
      expect(world.playerAltitude, greaterThan(34));
    });

    test('late collision ends once and does not trigger repeatedly', () {
      final world = TrainRunnerWorld();
      world.entities
        ..clear()
        ..add(
          RunnerEntity(
            kind: RunnerEntityKind.obstacle,
            x: TrainRunnerWorld.playerX + 14,
          ),
        );

      expect(world.update(.001), contains(RunnerCue.collision));
      expect(world.status, RunnerStatus.gameOver);
      expect(world.update(.05), isEmpty);
      expect(world.entities, isEmpty);
    });

    test('a near-landing jump input is buffered', () {
      final world = TrainRunnerWorld();
      world.entities.clear();
      world.jump();

      while (!(world.playerVelocity < 0 && world.playerAltitude < 40)) {
        world.update(.02);
      }

      expect(world.jump(), isFalse);
      expect(world.jumpBufferRemaining, greaterThan(0));
      final cues = <RunnerCue>[];
      for (var i = 0; i < 8; i++) {
        cues.addAll(world.update(.02));
      }

      expect(cues, contains(RunnerCue.jump));
      expect(world.isAirborne, isTrue);
      expect(world.playerVelocity, greaterThan(0));
    });

    test('fast fall accelerates an airborne train downward', () {
      final world = TrainRunnerWorld();
      world.entities.clear();
      world.jump();
      world.update(.1);

      expect(world.fastFall(), isTrue);
      expect(world.playerVelocity, -700);
    });

    test('down input ducks on ground and fast-falls in the air', () {
      final world = TrainRunnerWorld();
      world.entities.clear();

      expect(world.pressDown(), isTrue);
      expect(world.isDucking, isTrue);
      world.releaseDown();
      expect(world.isDucking, isFalse);

      world.jump();
      world.update(.1);
      expect(world.pressDown(), isTrue);
      expect(world.isDucking, isFalse);
      expect(world.playerVelocity, -700);
    });

    test('duck clears an overhead obstacle but standing collides', () {
      RunnerEntity overhead() => RunnerEntity(
        kind: RunnerEntityKind.obstacle,
        obstacleType: RunnerObstacleType.overhead,
        x: TrainRunnerWorld.playerX + 14,
      );

      final standing = TrainRunnerWorld();
      standing.entities
        ..clear()
        ..add(overhead());
      expect(standing.update(.001), contains(RunnerCue.collision));

      final ducking = TrainRunnerWorld();
      ducking.entities
        ..clear()
        ..add(overhead());
      ducking.pressDown();
      expect(ducking.update(.001), isNot(contains(RunnerCue.collision)));
      expect(ducking.status, RunnerStatus.running);
      for (var i = 0; i < 10; i++) {
        ducking.update(.05);
      }
      expect(ducking.successfulDucks, 1);
    });

    test('distance, coins, and broken barriers compose the score', () {
      final world = TrainRunnerWorld();
      world.entities
        ..clear()
        ..add(
          RunnerEntity(
            kind: RunnerEntityKind.coin,
            x: TrainRunnerWorld.playerX + 14,
            altitude: 26,
          ),
        );

      expect(world.update(.001), contains(RunnerCue.coin));
      expect(world.tickets, 1);
      expect(world.score, greaterThanOrEqualTo(100));

      world.entities.add(
        RunnerEntity(
          kind: RunnerEntityKind.obstacle,
          x: TrainRunnerWorld.playerX + 14,
        ),
      );
      expect(world.boost(), isTrue);
      expect(world.update(.001), contains(RunnerCue.obstacleBreak));
      expect(world.obstaclesBroken, 1);
      expect(world.score, greaterThanOrEqualTo(150));
    });

    test('boost increases speed and respects its cooldown', () {
      final world = TrainRunnerWorld();
      world.entities.clear();
      final normalSpeed = world.speed;

      expect(world.boost(), isTrue);
      expect(world.speed, closeTo(normalSpeed * 1.55, .01));
      expect(world.boostRemaining, TrainRunnerWorld.boostDuration);
      expect(world.boostCooldownRemaining, TrainRunnerWorld.boostCooldown);
      expect(world.boost(), isFalse);

      for (var i = 0; i < 130; i++) {
        world.update(.05);
        if (world.status == RunnerStatus.gameOver) break;
      }
      expect(world.boostRemaining, 0);
    });

    test('scripted sequence introduces coins, duck, then boost', () {
      final world = TrainRunnerWorld();
      world.entities.clear();

      while (world.distance < 310) {
        world.update(.05);
      }
      expect(
        world.entities.where((entity) => entity.kind == RunnerEntityKind.coin),
        hasLength(5),
      );

      world.entities.clear();
      while (world.distance < 660) {
        world.update(.05);
      }
      expect(
        world.entities.any(
          (entity) =>
              entity.kind == RunnerEntityKind.obstacle &&
              entity.obstacleType == RunnerObstacleType.overhead,
        ),
        isTrue,
      );

      world.entities.clear();
      while (world.distance < 950) {
        world.update(.05);
      }
      expect(
        world.entities.any(
          (entity) =>
              entity.kind == RunnerEntityKind.obstacle &&
              entity.obstacleType == RunnerObstacleType.ground,
        ),
        isTrue,
      );
    });

    test('pause freezes score, distance, and entities', () {
      final world = TrainRunnerWorld();
      final initialX = world.entities.first.x;
      world.pause();

      expect(world.update(1), isEmpty);
      expect(world.distance, 0);
      expect(world.score, 0);
      expect(world.entities.first.x, initialX);
    });
  });
}
