import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../domain/rail_adventure_catalog.dart';
import '../domain/train_runner_world.dart';

class RunnerSnapshot {
  const RunnerSnapshot({
    required this.score,
    required this.tickets,
    required this.successfulDucks,
    required this.obstaclesBroken,
    required this.canBoost,
    required this.isBoosting,
    required this.boostRemaining,
    required this.boostCooldown,
    required this.isDucking,
    required this.tutorialStep,
    required this.status,
    required this.theme,
    required this.themeTransition,
    required this.cityLabelVisible,
  });

  factory RunnerSnapshot.fromWorld(TrainRunnerWorld world) => RunnerSnapshot(
    score: world.score,
    tickets: world.tickets,
    successfulDucks: world.successfulDucks,
    obstaclesBroken: world.obstaclesBroken,
    canBoost: world.canBoost,
    isBoosting: world.isBoosting,
    boostRemaining: world.boostRemaining,
    boostCooldown: world.boostCooldownRemaining,
    isDucking: world.isDucking,
    tutorialStep: world.tutorialStep,
    status: world.status,
    theme: railAdventureThemeForScore(world.score),
    themeTransition: 1,
    cityLabelVisible: false,
  );

  final int score;
  final int tickets;
  final int successfulDucks;
  final int obstaclesBroken;
  final bool canBoost;
  final bool isBoosting;
  final double boostRemaining;
  final double boostCooldown;
  final bool isDucking;
  final RunnerTutorialStep tutorialStep;
  final RunnerStatus status;
  final RailAdventureTheme theme;
  final double themeTransition;
  final bool cityLabelVisible;

  RunnerSnapshot copyWithTheme({
    required RailAdventureTheme theme,
    required double transition,
    required bool cityLabelVisible,
  }) => RunnerSnapshot(
    score: score,
    tickets: tickets,
    successfulDucks: successfulDucks,
    obstaclesBroken: obstaclesBroken,
    canBoost: canBoost,
    isBoosting: isBoosting,
    boostRemaining: boostRemaining,
    boostCooldown: boostCooldown,
    isDucking: isDucking,
    tutorialStep: tutorialStep,
    status: status,
    theme: theme,
    themeTransition: transition,
    cityLabelVisible: cityLabelVisible,
  );

  double get boostProgress => isBoosting
      ? (boostRemaining / TrainRunnerWorld.boostDuration).clamp(0, 1)
      : canBoost
      ? 1
      : (1 - boostCooldown / TrainRunnerWorld.boostCooldown).clamp(0, 1);
}

class TrainRunnerGame extends FlameGame {
  static const double themeTransitionDuration = 1.4;

  TrainRunnerGame({
    required this.onSnapshot,
    required this.onCue,
    required this.onGameOver,
    TrainRunnerWorld? runnerWorld,
    String selectedSkinId = 'pelopor',
    this.reducedMotion = false,
  }) : runnerWorld = runnerWorld ?? TrainRunnerWorld(),
       _selectedSkinId = selectedSkinId,
       _requestedSkinId = selectedSkinId;

  final TrainRunnerWorld runnerWorld;
  final ValueChanged<RunnerSnapshot> onSnapshot;
  final ValueChanged<RunnerCue> onCue;
  final VoidCallback onGameOver;
  bool reducedMotion;
  String get selectedSkinId => _selectedSkinId;

  final Map<RailAdventureTheme, ui.Image> _farBackgrounds = {};
  final Map<RailAdventureTheme, ui.Image> _midgrounds = {};
  final Map<String, ui.Image> _skinSprites = {};
  final Map<RailAdventureTheme, Future<void>> _themeLoads = {};
  final Map<String, Future<void>> _skinLoads = {};
  String _selectedSkinId;
  String _requestedSkinId;
  ui.Image? _ballastTexture;
  ui.Image? _barrierSprite;
  ui.Image? _overheadBarrierSprite;
  double _snapshotClock = 0;
  double _boostVisualStrength = 0;
  final List<_RunnerEffect> _effects = [];
  RailAdventureTheme _theme = RailAdventureTheme.jakarta;
  RailAdventureTheme _previousTheme = RailAdventureTheme.jakarta;
  double _themeTransition = 1;
  double _cityLabelRemaining = 0;

  @override
  Color backgroundColor() => const Color(0xFF2A1070);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final foregroundLoad = images.loadAll(const [
      'games/train_runner/v4/rail_ballast_texture.webp',
      'games/train_runner/v4/ground_barrier.webp',
      'games/train_runner/v4/overhead_barrier.webp',
    ]);
    await Future.wait([
      foregroundLoad,
      _ensureThemeLoaded(RailAdventureTheme.jakarta),
      _ensureSkinLoaded(_selectedSkinId),
    ]);
    final foreground = await foregroundLoad;
    _ballastTexture = foreground[0];
    _barrierSprite = foreground[1];
    _overheadBarrierSprite = foreground[2];
    _emitSnapshot();
  }

  Future<void> _ensureThemeLoaded(RailAdventureTheme theme) =>
      _themeLoads.putIfAbsent(theme, () async {
        final loaded = await images.loadAll([theme.farAsset, theme.midAsset]);
        _farBackgrounds[theme] = loaded[0];
        _midgrounds[theme] = loaded[1];
      });

  Future<void> _ensureSkinLoaded(String id) =>
      _skinLoads.putIfAbsent(id, () async {
        final skin = railAdventureSkinById(id);
        final path = skin.assetPath.replaceFirst('assets/images/', '');
        _skinSprites[id] = await images.load(path);
      });

  void _clearTheme(RailAdventureTheme theme) {
    if (theme == RailAdventureTheme.jakarta ||
        theme == _theme ||
        !_farBackgrounds.containsKey(theme)) {
      return;
    }
    _farBackgrounds.remove(theme);
    _midgrounds.remove(theme);
    _themeLoads.remove(theme);
    images
      ..clear(theme.farAsset)
      ..clear(theme.midAsset);
  }

  @override
  void update(double dt) {
    super.update(dt);
    runnerWorld.viewportWidth = math.max(320, size.x);
    final priorStatus = runnerWorld.status;
    final cues = runnerWorld.update(dt);
    if (runnerWorld.score >= 3000) {
      unawaited(_ensureThemeLoaded(RailAdventureTheme.cirebon));
    }
    if (runnerWorld.score >= 7000) {
      unawaited(_ensureThemeLoaded(RailAdventureTheme.yogyakarta));
    }
    final desiredTheme = railAdventureThemeForScore(runnerWorld.score);
    if (desiredTheme != _theme && _farBackgrounds.containsKey(desiredTheme)) {
      _previousTheme = _theme;
      _theme = desiredTheme;
      _themeTransition = reducedMotion ? 1 : 0;
      _cityLabelRemaining = 1.8;
    }
    if (_themeTransition < 1) {
      _themeTransition = math.min(
        1,
        _themeTransition + dt / themeTransitionDuration,
      );
      if (_themeTransition >= 1) _clearTheme(_previousTheme);
    }
    _cityLabelRemaining = math.max(0, _cityLabelRemaining - dt);
    final boostTarget = runnerWorld.isBoosting ? 1.0 : 0.0;
    final response = boostTarget > _boostVisualStrength ? 5.6 : 3.0;
    _boostVisualStrength +=
        (boostTarget - _boostVisualStrength) * math.min(1, dt * response);
    for (final cue in cues) {
      onCue(cue);
      if (cue == RunnerCue.coin) {
        _addEffect(_RunnerEffect.sparkle());
      } else if (cue == RunnerCue.landing) {
        _addEffect(_RunnerEffect.dust());
      } else if (cue == RunnerCue.obstacleBreak) {
        _addEffect(_RunnerEffect.shards());
      }
    }
    for (final effect in _effects) {
      effect.age += dt;
    }
    _effects.removeWhere((effect) => effect.age >= effect.duration);

    _snapshotClock += dt;
    if (_snapshotClock >= .08 || cues.isNotEmpty) {
      _snapshotClock = 0;
      _emitSnapshot();
    }
    if (priorStatus != RunnerStatus.gameOver &&
        runnerWorld.status == RunnerStatus.gameOver) {
      onGameOver();
    }
  }

  void _addEffect(_RunnerEffect effect) {
    const maxActiveEffects = 24;
    if (_effects.length >= maxActiveEffects) _effects.removeAt(0);
    _effects.add(effect);
  }

  bool jump() {
    final changed = runnerWorld.jump();
    if (changed) {
      onCue(RunnerCue.jump);
      _emitSnapshot();
    }
    return changed;
  }

  bool pressDown() {
    final changed = runnerWorld.pressDown();
    if (changed) _emitSnapshot();
    return changed;
  }

  void releaseDown() {
    runnerWorld.releaseDown();
    _emitSnapshot();
  }

  bool boost() {
    final changed = runnerWorld.boost();
    if (changed) {
      onCue(RunnerCue.boost);
      _emitSnapshot();
    }
    return changed;
  }

  void pauseGame() {
    runnerWorld.pause();
    pauseEngine();
    _emitSnapshot();
  }

  void resumeGame() {
    runnerWorld.resume();
    resumeEngine();
    _emitSnapshot();
  }

  void restartGame() {
    runnerWorld.restart();
    _effects.clear();
    _boostVisualStrength = 0;
    _theme = RailAdventureTheme.jakarta;
    _previousTheme = _theme;
    _themeTransition = 1;
    _cityLabelRemaining = 0;
    for (final theme in RailAdventureTheme.values) {
      if (theme != RailAdventureTheme.jakarta) _clearTheme(theme);
    }
    resumeEngine();
    _emitSnapshot();
  }

  Future<void> setSelectedSkin(String id) async {
    if (!railAdventureSkins.any((skin) => skin.id == id)) return;
    _requestedSkinId = id;
    await _ensureSkinLoaded(id);
    if (_requestedSkinId != id) {
      if (id != _selectedSkinId) {
        final stalePath = railAdventureSkinById(
          id,
        ).assetPath.replaceFirst('assets/images/', '');
        _skinSprites.remove(id);
        _skinLoads.remove(id);
        images.clear(stalePath);
      }
      return;
    }
    final previousId = _selectedSkinId;
    _selectedSkinId = id;
    if (previousId == id) return;
    final previousPath = railAdventureSkinById(
      previousId,
    ).assetPath.replaceFirst('assets/images/', '');
    _skinSprites.remove(previousId);
    _skinLoads.remove(previousId);
    images.clear(previousPath);
  }

  void _emitSnapshot() {
    onSnapshot(
      RunnerSnapshot.fromWorld(runnerWorld).copyWithTheme(
        theme: _theme,
        transition: _themeTransition,
        cityLabelVisible: _cityLabelRemaining > 0,
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    _drawBackground(canvas);
    final groundY = size.y * .83;
    _drawBridge(canvas, groundY);
    for (final entity in runnerWorld.entities) {
      switch (entity.kind) {
        case RunnerEntityKind.coin:
          _drawCoin(canvas, entity.x, groundY - 40 - entity.altitude);
        case RunnerEntityKind.obstacle:
          if (entity.obstacleType == RunnerObstacleType.overhead) {
            _drawOverheadObstacle(canvas, entity.x, groundY);
          } else {
            _drawObstacle(
              canvas,
              entity.x,
              groundY - entity.height - 4,
              entity.width,
              entity.height,
            );
          }
      }
    }
    _drawTrain(canvas, groundY);
    _drawEffects(canvas, groundY);
    super.render(canvas);
  }

  void _drawBackground(Canvas canvas) {
    final bounds = Rect.fromLTWH(0, 0, size.x, size.y);
    final image = _farBackgrounds[_theme];
    if (image == null) {
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101D3D), Color(0xFF344F73), Color(0xFF17233D)],
        ).createShader(bounds);
      canvas.drawRect(bounds, paint);
      return;
    }

    void paintFar(ui.Image source, double opacity) {
      final height = source.height.toDouble();
      final width = math.min(
        source.width.toDouble(),
        height * (size.x / size.y),
      );
      final scrollMax = math.max(1, source.width - width);
      final left = (runnerWorld.distance * .035) % scrollMax;
      canvas.drawImageRect(
        source,
        Rect.fromLTWH(left, 0, width, height),
        bounds,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, opacity),
      );
    }

    final easedTransition = Curves.easeInOutCubic.transform(
      _themeTransition.clamp(0, 1),
    );
    if (_themeTransition < 1) {
      final previous = _farBackgrounds[_previousTheme];
      if (previous != null) paintFar(previous, 1 - easedTransition);
    }
    paintFar(image, easedTransition);
    final haze = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x120A1630), Color(0x66202E49)],
        stops: [.3, 1],
      ).createShader(bounds);
    canvas.drawRect(bounds, haze);

    void paintMidground(ui.Image midground, double opacity) {
      final groundY = size.y * .83;
      final destinationHeight = size.y * .42;
      final destinationWidth =
          destinationHeight * midground.width / midground.height;
      final scroll = (runnerWorld.distance * .12) % destinationWidth;
      final source = Rect.fromLTWH(
        0,
        0,
        midground.width.toDouble(),
        midground.height.toDouble(),
      );
      for (
        double x = -destinationWidth - scroll;
        x < size.x + destinationWidth;
        x += destinationWidth
      ) {
        canvas.drawImageRect(
          midground,
          source,
          Rect.fromLTWH(
            x,
            groundY - destinationHeight + 8,
            destinationWidth,
            destinationHeight,
          ),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Color.fromRGBO(255, 255, 255, opacity),
        );
      }
    }

    if (_themeTransition < 1) {
      final previous = _midgrounds[_previousTheme];
      if (previous != null) paintMidground(previous, 1 - easedTransition);
    }
    final midground = _midgrounds[_theme];
    if (midground != null) paintMidground(midground, easedTransition);
  }

  void _drawBridge(Canvas canvas, double groundY) {
    final movement = runnerWorld.distance * (1 + _boostVisualStrength * .55);
    final ballast = _ballastTexture;
    final ballastTop = groundY - 16;
    final ballastHeight = size.y - ballastTop;
    if (ballast != null) {
      final tileWidth = math.max(
        210.0,
        ballastHeight * ballast.width / ballast.height,
      );
      final ballastOffset = (movement * .72) % tileWidth;
      final source = Rect.fromLTWH(
        0,
        0,
        ballast.width.toDouble(),
        ballast.height.toDouble(),
      );
      for (
        double x = -tileWidth - ballastOffset;
        x < size.x + tileWidth;
        x += tileWidth
      ) {
        canvas.drawImageRect(
          ballast,
          source,
          Rect.fromLTWH(x, ballastTop, tileWidth, ballastHeight),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = const Color.fromRGBO(185, 199, 218, .58),
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(0, ballastTop, size.x, ballastHeight),
        Paint()..color = const Color(0x2B08182E),
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, ballastTop, size.x, ballastHeight),
        Paint()..color = const Color(0xFF142139),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, groundY - 7, size.x, 4),
      Paint()..color = const Color(0xFFB6C3D5),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, groundY + 7, size.x, 4),
      Paint()..color = const Color(0xFF75849A),
    );
    final sleeperPaint = Paint()
      ..color = const Color(0xFF25354D)
      ..strokeWidth = 3;
    final offset = movement % 34;
    for (double x = -offset; x < size.x + 34; x += 34) {
      canvas.drawLine(
        Offset(x, groundY - 9),
        Offset(x + 8, groundY + 13),
        sleeperPaint,
      );
    }
    if (_boostVisualStrength > .02) {
      for (var i = 0; i < 3; i++) {
        final y = groundY + 23 + i * 15;
        final streakOffset = (movement * (1.25 + i * .12)) % 150;
        for (double x = -streakOffset; x < size.x + 120; x += 150) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, 62, 2),
              const Radius.circular(2),
            ),
            Paint()
              ..color = Color.fromRGBO(
                100,
                181,
                255,
                _boostVisualStrength * (.2 - i * .035),
              ),
          );
        }
      }
    }
  }

  void _drawTrain(Canvas canvas, double groundY) {
    final altitude = runnerWorld.playerAltitude;
    final visualHeight = runnerWorld.isDucking
        ? TrainRunnerWorld.playerVisualHeight * .72
        : TrainRunnerWorld.playerVisualHeight;
    final visualWidth = TrainRunnerWorld.playerVisualWidth;
    final playerCenterX = TrainRunnerWorld.playerX + 14;
    final rect = Rect.fromLTWH(
      playerCenterX - visualWidth / 2 + _boostVisualStrength * 6,
      groundY - visualHeight - 4 - altitude,
      visualWidth,
      visualHeight,
    );
    if (_boostVisualStrength > .02) {
      for (var i = 0; i < 4; i++) {
        final y = rect.center.dy - 15 + i * 10;
        canvas.drawLine(
          Offset(rect.left - 8, y),
          Offset(rect.left - 32 - i * 11, y + (i - 1.5) * 2),
          Paint()
            ..color = Color.fromRGBO(
              122,
              190,
              255,
              _boostVisualStrength * (.34 - i * .055),
            )
            ..strokeWidth = 4 - i * .55
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    final trainSprite = _skinSprites[_selectedSkinId];
    if (trainSprite != null) {
      paintImage(
        canvas: canvas,
        rect: rect,
        image: trainSprite,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    } else {
      _drawFallbackTrain(canvas, rect);
    }
    if (_boostVisualStrength > .02) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(1.5), const Radius.circular(16)),
        Paint()
          ..color = Color.fromRGBO(117, 189, 255, _boostVisualStrength * .8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawFallbackTrain(Canvas canvas, Rect rect) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(15)),
      Paint()..color = const Color(0xFFF8FAFF),
    );
    final nose = Path()
      ..moveTo(rect.right - 28, rect.top)
      ..quadraticBezierTo(rect.right + 8, rect.top + 6, rect.right, rect.bottom)
      ..lineTo(rect.right - 32, rect.bottom)
      ..close();
    canvas.drawPath(nose, Paint()..color = const Color(0xFFF8FAFF));
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - 17, rect.width + 2, 6),
      Paint()..color = const Color(0xFFF26A3D),
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - 11, rect.width + 2, 6),
      Paint()..color = const Color(0xFF3559DB),
    );
    final windowPaint = Paint()..color = const Color(0xFF3155C8);
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left + 12 + i * 20, rect.top + 10, 15, 16),
          const Radius.circular(3),
        ),
        windowPaint,
      );
    }
    canvas.drawCircle(
      Offset(rect.right - 13, rect.bottom - 22),
      4,
      Paint()..color = const Color(0xFFFFD86A),
    );
    for (final wheelX in [rect.left + 26, rect.right - 25]) {
      canvas.drawCircle(
        Offset(wheelX, rect.bottom + 2),
        8,
        Paint()..color = const Color(0xFF171747),
      );
      canvas.drawCircle(
        Offset(wheelX, rect.bottom + 2),
        3,
        Paint()..color = const Color(0xFF8D8BC4),
      );
    }
  }

  void _drawCoin(Canvas canvas, double x, double y) {
    canvas.drawCircle(
      Offset(x, y),
      18,
      Paint()
        ..color = const Color(0x2EFFD15A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      Offset(x, y),
      14,
      Paint()..color = const Color(0xFFFFC94E),
    );
    canvas.drawCircle(
      Offset(x, y),
      10,
      Paint()
        ..color = const Color(0xFFFFE894)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset(x, y),
      4,
      Paint()..color = const Color(0xFFB96C08),
    );
  }

  void _drawObstacle(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
  ) {
    final barrierSprite = _barrierSprite;
    if (barrierSprite != null) {
      paintImage(
        canvas: canvas,
        rect: Rect.fromCenter(
          center: Offset(x, y + height / 2),
          width: width,
          height: height,
        ),
        image: barrierSprite,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.high,
      );
      return;
    }
    final legs = Paint()
      ..color = const Color(0xFFE8E4FF)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x - 14, y + 17), Offset(x - 18, y + 42), legs);
    canvas.drawLine(Offset(x + 14, y + 17), Offset(x + 18, y + 42), legs);
    final bar = Rect.fromCenter(
      center: Offset(x, y + 12),
      width: 46,
      height: 15,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFF7F4),
    );
    for (double stripe = bar.left - 8; stripe < bar.right; stripe += 16) {
      final path = Path()
        ..moveTo(stripe, bar.bottom)
        ..lineTo(stripe + 10, bar.top)
        ..lineTo(stripe + 18, bar.top)
        ..lineTo(stripe + 8, bar.bottom)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFEF6048));
    }
  }

  void _drawOverheadObstacle(Canvas canvas, double x, double groundY) {
    final overheadSprite = _overheadBarrierSprite;
    if (overheadSprite != null) {
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(x - 52, 0, x + 52, groundY + 3));
      paintImage(
        canvas: canvas,
        rect: Rect.fromCenter(
          center: Offset(x, groundY - 27),
          width: 78,
          height: 54,
        ),
        image: overheadSprite,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
      canvas.restore();
      return;
    }
    final frame = Paint()
      ..color = const Color(0xFF344A66)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(x - 34, groundY - 5),
      Offset(x - 34, groundY - 70),
      frame,
    );
    canvas.drawLine(
      Offset(x + 34, groundY - 5),
      Offset(x + 34, groundY - 70),
      frame,
    );
    canvas.drawLine(
      Offset(x - 34, groundY - 68),
      Offset(x + 34, groundY - 68),
      frame,
    );
    final sign = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, groundY - 46), width: 58, height: 22),
      const Radius.circular(4),
    );
    canvas.drawRRect(sign, Paint()..color = const Color(0xFFFFF7F1));
    for (double stripe = sign.left - 6; stripe < sign.right; stripe += 18) {
      final path = Path()
        ..moveTo(stripe, sign.bottom)
        ..lineTo(stripe + 11, sign.top)
        ..lineTo(stripe + 19, sign.top)
        ..lineTo(stripe + 8, sign.bottom)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFEF694C));
    }
  }

  void _drawEffects(Canvas canvas, double groundY) {
    for (final effect in _effects) {
      final progress = effect.age / effect.duration;
      final alpha = (1 - progress).clamp(0.0, 1.0);
      if (effect.kind == _RunnerEffectKind.sparkle) {
        final center = Offset(TrainRunnerWorld.playerX + 30, groundY - 92);
        for (var i = 0; i < 4; i++) {
          final angle = i * math.pi / 2;
          final distance = 12 + progress * 28;
          canvas.drawCircle(
            center + Offset(math.cos(angle), math.sin(angle)) * distance,
            2.5,
            Paint()..color = Color.fromRGBO(255, 218, 92, alpha),
          );
        }
      } else if (effect.kind == _RunnerEffectKind.dust) {
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(
            Offset(
              TrainRunnerWorld.playerX - 20 + i * 12,
              groundY - progress * (10 + i),
            ),
            5 * (1 - progress),
            Paint()..color = Color.fromRGBO(211, 199, 255, alpha * .55),
          );
        }
      } else {
        final center = Offset(TrainRunnerWorld.playerX + 48, groundY - 27);
        for (var i = 0; i < 7; i++) {
          final direction = -1.2 + i * .4;
          final travel = 10 + progress * (24 + i * 2);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center:
                    center +
                    Offset(
                      math.cos(direction) * travel,
                      math.sin(direction) * travel,
                    ),
                width: 5 * (1 - progress) + 1,
                height: 3 * (1 - progress) + 1,
              ),
              const Radius.circular(2),
            ),
            Paint()..color = Color.fromRGBO(104, 183, 255, alpha),
          );
        }
      }
    }
  }
}

enum _RunnerEffectKind { sparkle, dust, shards }

class _RunnerEffect {
  _RunnerEffect._(this.kind, this.duration);

  factory _RunnerEffect.sparkle() =>
      _RunnerEffect._(_RunnerEffectKind.sparkle, .38);
  factory _RunnerEffect.dust() => _RunnerEffect._(_RunnerEffectKind.dust, .3);
  factory _RunnerEffect.shards() =>
      _RunnerEffect._(_RunnerEffectKind.shards, .2);

  final _RunnerEffectKind kind;
  final double duration;
  double age = 0;
}
