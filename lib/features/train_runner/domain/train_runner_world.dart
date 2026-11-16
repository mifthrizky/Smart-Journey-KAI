import 'dart:math' as math;

enum RunnerStatus { running, paused, gameOver }

enum RunnerEntityKind { coin, obstacle }

enum RunnerObstacleType { ground, overhead }

enum RunnerCue { jump, coin, boost, landing, collision, obstacleBreak }

enum RunnerTutorialStep { jump, collect, duck, boost, complete }

class RunnerEntity {
  RunnerEntity({
    required this.kind,
    required this.x,
    this.altitude = 0,
    this.obstacleType = RunnerObstacleType.ground,
    double? width,
    double? height,
  }) : width = width ?? (kind == RunnerEntityKind.coin ? 28 : 46),
       height = height ?? (kind == RunnerEntityKind.coin ? 28 : 42);

  final RunnerEntityKind kind;
  double x;
  final double altitude;
  final RunnerObstacleType obstacleType;
  final double width;
  final double height;
  bool resolved = false;
}

class TrainRunnerWorld {
  TrainRunnerWorld({this.viewportWidth = 390}) {
    restart();
  }

  static const double playerX = 62;
  // The locomotive skins are compact cab/head illustrations, not long train
  // cars. Keep the render box close to their native aspect ratio while the
  // forgiving gameplay hitbox remains unchanged below.
  static const double playerVisualWidth = 72;
  static const double playerVisualHeight = 50;
  static const double playerHitboxWidth = 56;
  static const double playerHitboxHeight = 30;
  static const double obstacleHitboxWidth = 30;
  static const double obstacleHitboxHeight = 34;
  static const double boostDuration = 2.5;
  static const double boostCooldown = 6;

  static const double _gravity = 1500;
  static const double _jumpVelocity = 590;
  static const double _boostMultiplier = 1.55;
  static const double _takeoffGraceDuration = .1;
  static const double _jumpBufferDuration = .12;
  static const double _duckDuration = .65;
  static const double _duckHitboxHeight = 14;
  static const double _overheadObstacleBottom = 27;
  static const double _overheadObstacleHeight = 18;

  double viewportWidth;
  final List<RunnerEntity> entities = [];

  RunnerStatus status = RunnerStatus.running;
  RunnerTutorialStep tutorialStep = RunnerTutorialStep.jump;
  double playerAltitude = 0;
  double playerVelocity = 0;
  double elapsed = 0;
  double distance = 0;
  double boostRemaining = 0;
  double boostCooldownRemaining = 0;
  double duckRemaining = 0;
  int tickets = 0;
  int obstaclesBroken = 0;
  int successfulDucks = 0;

  double _takeoffGraceRemaining = 0;
  double _jumpBufferRemaining = 0;
  int _scriptedSpawnIndex = 0;
  int _proceduralPattern = 0;
  double _nextProceduralDistance = 1320;

  static const List<double> _scriptedSpawnDistances = [300, 650, 940];

  bool get isBoosting => boostRemaining > 0;
  bool get canBoost =>
      status == RunnerStatus.running && boostCooldownRemaining <= 0;
  bool get isAirborne => playerAltitude > 0 || playerVelocity != 0;
  bool get isDucking => duckRemaining > 0 && !isAirborne;
  double get normalSpeed => math.min(230, 180 + elapsed * 1.1);
  double get speed => normalSpeed * (isBoosting ? _boostMultiplier : 1);
  int get score => distance.floor() + tickets * 100 + obstaclesBroken * 50;
  double get takeoffGraceRemaining => _takeoffGraceRemaining;
  double get jumpBufferRemaining => _jumpBufferRemaining;

  void restart() {
    status = RunnerStatus.running;
    tutorialStep = RunnerTutorialStep.jump;
    playerAltitude = 0;
    playerVelocity = 0;
    elapsed = 0;
    distance = 0;
    boostRemaining = 0;
    boostCooldownRemaining = 0;
    duckRemaining = 0;
    tickets = 0;
    obstaclesBroken = 0;
    successfulDucks = 0;
    _takeoffGraceRemaining = 0;
    _jumpBufferRemaining = 0;
    _scriptedSpawnIndex = 0;
    _proceduralPattern = 0;
    _nextProceduralDistance = 1320;
    entities
      ..clear()
      ..add(
        RunnerEntity(kind: RunnerEntityKind.obstacle, x: viewportWidth + 70),
      );
  }

  List<RunnerCue> update(double dt) {
    if (status != RunnerStatus.running || dt <= 0) return const [];
    final cues = <RunnerCue>[];
    final safeDt = math.min(dt, 0.05);
    elapsed += safeDt;
    distance += speed * safeDt;
    boostRemaining = math.max(0, boostRemaining - safeDt);
    boostCooldownRemaining = math.max(0, boostCooldownRemaining - safeDt);
    duckRemaining = math.max(0, duckRemaining - safeDt);
    _takeoffGraceRemaining = math.max(0, _takeoffGraceRemaining - safeDt);
    _jumpBufferRemaining = math.max(0, _jumpBufferRemaining - safeDt);

    _updateJump(safeDt, cues);
    _spawnForDistance();

    for (final entity in entities) {
      entity.x -= speed * safeDt;
    }

    for (final entity in entities) {
      if (entity.resolved) continue;
      switch (entity.kind) {
        case RunnerEntityKind.coin:
          if (_collectsCoin(entity)) {
            entity.resolved = true;
            tickets++;
            if (tutorialStep == RunnerTutorialStep.collect) {
              tutorialStep = RunnerTutorialStep.duck;
            }
            cues.add(RunnerCue.coin);
          }
        case RunnerEntityKind.obstacle:
          if (!_collidesWithObstacle(entity)) continue;
          entity.resolved = true;
          if (isBoosting) {
            obstaclesBroken++;
            cues.add(RunnerCue.obstacleBreak);
          } else {
            status = RunnerStatus.gameOver;
            cues.add(RunnerCue.collision);
          }
      }
    }

    for (final entity in entities) {
      if (entity.resolved || entity.kind != RunnerEntityKind.obstacle) continue;
      if (entity.x < playerX - playerHitboxWidth) {
        entity.resolved = true;
        if (entity.obstacleType == RunnerObstacleType.overhead && isDucking) {
          successfulDucks++;
          if (tutorialStep == RunnerTutorialStep.duck) {
            tutorialStep = RunnerTutorialStep.boost;
          }
        }
      }
    }

    entities.removeWhere((entity) => entity.x < -80 || entity.resolved);
    return cues;
  }

  bool jump() {
    if (status != RunnerStatus.running) return false;
    if (isAirborne) {
      _jumpBufferRemaining = _jumpBufferDuration;
      return false;
    }
    _startJump();
    if (tutorialStep == RunnerTutorialStep.jump) {
      tutorialStep = RunnerTutorialStep.collect;
    }
    return true;
  }

  bool fastFall() {
    if (status != RunnerStatus.running || playerAltitude <= 0) return false;
    playerVelocity = math.min(playerVelocity, -700);
    return true;
  }

  bool pressDown() {
    if (status != RunnerStatus.running) return false;
    if (isAirborne) return fastFall();
    duckRemaining = _duckDuration;
    return true;
  }

  void releaseDown() {
    if (!isAirborne) duckRemaining = 0;
  }

  bool boost() {
    if (!canBoost) return false;
    boostRemaining = boostDuration;
    boostCooldownRemaining = boostCooldown;
    if (tutorialStep == RunnerTutorialStep.boost) {
      tutorialStep = RunnerTutorialStep.complete;
    }
    return true;
  }

  void pause() {
    if (status == RunnerStatus.running) status = RunnerStatus.paused;
  }

  void resume() {
    if (status == RunnerStatus.paused) status = RunnerStatus.running;
  }

  void _startJump() {
    playerVelocity = _jumpVelocity;
    _takeoffGraceRemaining = _takeoffGraceDuration;
  }

  void _updateJump(double dt, List<RunnerCue> cues) {
    final wasAirborne = isAirborne;
    if (wasAirborne) {
      playerVelocity -= _gravity * dt;
      playerAltitude += playerVelocity * dt;
      if (playerAltitude <= 0) {
        playerAltitude = 0;
        playerVelocity = 0;
        cues.add(RunnerCue.landing);
        if (_jumpBufferRemaining > 0) {
          _jumpBufferRemaining = 0;
          _startJump();
          cues.add(RunnerCue.jump);
        }
      }
    }
  }

  bool _collectsCoin(RunnerEntity coin) {
    final playerCenterX = playerX + 14;
    final playerCenterY = playerAltitude + 26;
    return (coin.x - playerCenterX).abs() < 43 &&
        (coin.altitude - playerCenterY).abs() < 31;
  }

  bool _collidesWithObstacle(RunnerEntity obstacle) {
    if (_takeoffGraceRemaining > 0) return false;
    final playerCenterX = playerX + 14;
    final horizontalOverlap =
        (obstacle.x - playerCenterX).abs() <
        (playerHitboxWidth + obstacleHitboxWidth) / 2;
    final playerBottom = playerAltitude + 4;
    final playerTop =
        playerBottom + (isDucking ? _duckHitboxHeight : playerHitboxHeight);
    final obstacleBottom = obstacle.obstacleType == RunnerObstacleType.overhead
        ? _overheadObstacleBottom
        : 0.0;
    final obstacleTop = obstacle.obstacleType == RunnerObstacleType.overhead
        ? _overheadObstacleBottom + _overheadObstacleHeight
        : obstacleHitboxHeight;
    final verticalOverlap =
        playerBottom < obstacleTop && playerTop > obstacleBottom;
    return horizontalOverlap && verticalOverlap;
  }

  void _spawnForDistance() {
    while (_scriptedSpawnIndex < _scriptedSpawnDistances.length &&
        distance >= _scriptedSpawnDistances[_scriptedSpawnIndex]) {
      if (_scriptedSpawnIndex == 0) {
        _spawnCoinArc();
      } else if (_scriptedSpawnIndex == 1) {
        entities.add(
          RunnerEntity(
            kind: RunnerEntityKind.obstacle,
            obstacleType: RunnerObstacleType.overhead,
            x: viewportWidth + 72,
            width: 58,
            height: 48,
          ),
        );
      } else {
        entities.add(
          RunnerEntity(kind: RunnerEntityKind.obstacle, x: viewportWidth + 72),
        );
      }
      _scriptedSpawnIndex++;
    }

    while (distance >= _nextProceduralDistance) {
      _spawnProceduralPattern(_proceduralPattern++);
      final spacing = math.max(250, 350 - elapsed * 1.4);
      _nextProceduralDistance += spacing;
    }
  }

  void _spawnCoinArc() {
    final start = viewportWidth + 55;
    const altitudes = [46.0, 66.0, 78.0, 66.0, 46.0];
    for (var i = 0; i < altitudes.length; i++) {
      entities.add(
        RunnerEntity(
          kind: RunnerEntityKind.coin,
          x: start + i * 43,
          altitude: altitudes[i],
        ),
      );
    }
  }

  void _spawnProceduralPattern(int index) {
    final start = viewportWidth + 60;
    switch (index % 4) {
      case 0:
        entities.add(RunnerEntity(kind: RunnerEntityKind.obstacle, x: start));
      case 1:
        _spawnCoinArc();
      case 2:
        entities
          ..add(
            RunnerEntity(
              kind: RunnerEntityKind.obstacle,
              obstacleType: RunnerObstacleType.overhead,
              x: start,
              width: 58,
              height: 48,
            ),
          )
          ..add(
            RunnerEntity(
              kind: RunnerEntityKind.coin,
              x: start + 4,
              altitude: 88,
            ),
          );
      case 3:
        for (var i = 0; i < 4; i++) {
          entities.add(
            RunnerEntity(
              kind: RunnerEntityKind.coin,
              x: start + i * 45,
              altitude: 48,
            ),
          );
        }
    }
  }
}
