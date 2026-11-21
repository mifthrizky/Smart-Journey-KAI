import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../features/puzzle_jalur/data/rail_rush_progress_store.dart';
import '../features/puzzle_jalur/domain/rail_rush_progress.dart';
import '../shared/state/demo_persistence.dart';
import '../shared/state/demo_state.dart';
import 'app.dart';
import 'router.dart';

enum StartupLoadPhase { restoringGame, restoringJourney, warmingAssets, ready }

extension StartupLoadPhasePresentation on StartupLoadPhase {
  double get progress => switch (this) {
    StartupLoadPhase.restoringGame => .16,
    StartupLoadPhase.restoringJourney => .46,
    StartupLoadPhase.warmingAssets => .76,
    StartupLoadPhase.ready => 1,
  };
}

class BootstrapResult {
  const BootstrapResult({
    required this.railRushStore,
    required this.demoStore,
    required this.railRushProgress,
    required this.demoProgress,
  });

  final RailRushProgressStore railRushStore;
  final DemoProgressStore demoStore;
  final RailRushProgress railRushProgress;
  final DemoPersistedState? demoProgress;
}

typedef BootstrapLoader = Future<BootstrapResult> Function();

class JelajahBootstrap extends StatefulWidget {
  const JelajahBootstrap({
    this.recordingMode = false,
    this.initialLocation,
    this.railRushStore,
    this.demoStore,
    this.bootstrapLoader,
    this.timeout = const Duration(seconds: 4),
    this.minimumDuration,
    this.warmAssets = true,
    super.key,
  });

  final bool recordingMode;
  final String? initialLocation;
  final RailRushProgressStore? railRushStore;
  final DemoProgressStore? demoStore;
  final BootstrapLoader? bootstrapLoader;
  final Duration timeout;
  final Duration? minimumDuration;
  final bool warmAssets;

  @override
  State<JelajahBootstrap> createState() => _JelajahBootstrapState();
}

class _JelajahBootstrapState extends State<JelajahBootstrap> {
  StartupLoadPhase _phase = StartupLoadPhase.restoringGame;
  BootstrapResult? _result;
  bool _started = false;
  bool _reducedMotion = false;

  Duration get _minimumDuration => _reducedMotion
      ? Duration.zero
      : widget.minimumDuration ??
            (widget.recordingMode
                ? const Duration(milliseconds: 1400)
                : Duration.zero);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ??
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
    if (_started) return;
    _started = true;
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final railRushStore = widget.railRushStore ?? RailRushProgressStore();
    final demoStore = widget.demoStore ?? SharedPreferencesDemoProgressStore();
    final deadline = DateTime.now().add(widget.timeout);
    final pacedTimeline = _minimumDuration > Duration.zero
        ? _runPacedTimeline()
        : null;
    BootstrapResult result;

    try {
      if (widget.bootstrapLoader case final loader?) {
        result = await _beforeDeadline<BootstrapResult>(
          loader(),
          BootstrapResult(
            railRushStore: railRushStore,
            demoStore: demoStore,
            railRushProgress: const RailRushProgress(),
            demoProgress: null,
          ),
          deadline,
        );
        _setActualPhase(StartupLoadPhase.warmingAssets);
      } else {
        final railRushProgress = await _beforeDeadline(
          railRushStore.load(),
          const RailRushProgress(),
          deadline,
        );
        _setActualPhase(StartupLoadPhase.restoringJourney);
        final demoProgress = await _beforeDeadline<DemoPersistedState?>(
          demoStore.load(railRushFallback: railRushProgress),
          null,
          deadline,
        );
        _setActualPhase(StartupLoadPhase.warmingAssets);
        result = BootstrapResult(
          railRushStore: railRushStore,
          demoStore: demoStore,
          railRushProgress: railRushProgress,
          demoProgress: demoProgress,
        );
      }

      if (widget.warmAssets && mounted) {
        await _beforeDeadline<void>(
          Future.wait([
            _precacheSafely(
              const AssetImage('assets/images/home/home_header_scene.webp'),
            ),
            _precacheSafely(
              const AssetImage(
                'assets/images/assistant/loko_companion_v2.webp',
              ),
            ),
          ]),
          null,
          deadline,
        );
      }
    } catch (_) {
      result = BootstrapResult(
        railRushStore: railRushStore,
        demoStore: demoStore,
        railRushProgress: const RailRushProgress(),
        demoProgress: null,
      );
    }

    _setActualPhase(StartupLoadPhase.ready);
    if (pacedTimeline != null) await pacedTimeline;
    if (!mounted) return;
    setState(() => _result = result);
  }

  Future<T> _beforeDeadline<T>(
    Future<T> operation,
    T fallback,
    DateTime deadline,
  ) async {
    final remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) return fallback;
    try {
      return await operation.timeout(remaining);
    } catch (_) {
      return fallback;
    }
  }

  Future<void> _precacheSafely(ImageProvider image) async {
    try {
      await precacheImage(image, context);
    } catch (_) {}
  }

  void _setActualPhase(StartupLoadPhase phase) {
    if (_minimumDuration > Duration.zero || !mounted) return;
    setState(() => _phase = phase);
  }

  Future<void> _runPacedTimeline() async {
    final totalMicros = _minimumDuration.inMicroseconds;
    final first = Duration(microseconds: (totalMicros * .18).round());
    final second = Duration(microseconds: (totalMicros * .28).round());
    final third = Duration(microseconds: (totalMicros * .29).round());
    final finish = _minimumDuration - first - second - third;

    await Future<void>.delayed(first);
    _setPacedPhase(StartupLoadPhase.restoringJourney);
    await Future<void>.delayed(second);
    _setPacedPhase(StartupLoadPhase.warmingAssets);
    await Future<void>.delayed(third);
    _setPacedPhase(StartupLoadPhase.ready);
    await Future<void>.delayed(finish);
  }

  void _setPacedPhase(StartupLoadPhase phase) {
    if (!mounted) return;
    setState(() => _phase = phase);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final child = result == null
        ? MaterialApp(
            key: const ValueKey('startup-loading-app'),
            title: 'Jelajah Nusantara',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: _StartupLoadingScreen(phase: _phase),
          )
        : ProviderScope(
            key: const ValueKey('jelajah-ready-app'),
            overrides: [
              appInitialLocationProvider.overrideWithValue(
                widget.initialLocation,
              ),
              railRushProgressStoreProvider.overrideWithValue(
                result.railRushStore,
              ),
              initialRailRushProgressProvider.overrideWithValue(
                result.railRushProgress,
              ),
              demoProgressStoreProvider.overrideWithValue(result.demoStore),
              initialDemoPersistedStateProvider.overrideWithValue(
                result.demoProgress,
              ),
            ],
            child: JelajahApp(recordingMode: widget.recordingMode),
          );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedSwitcher(
        duration: _reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: child,
      ),
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen({required this.phase});

  final StartupLoadPhase phase;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.deepPurple,
      body: Semantics(
        container: true,
        liveRegion: true,
        label: 'Memuat Jelajah Nusantara',
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final shortViewport = constraints.maxHeight < 700;
              final compact = constraints.maxHeight < 820;
              final sceneHeight = shortViewport
                  ? (constraints.maxHeight * .37).clamp(210.0, 230.0)
                  : (constraints.maxHeight * .36).clamp(280.0, 330.0);
              return Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(.62, -.52),
                        radius: 1.2,
                        colors: [
                          Color(0xFF7556DF),
                          Color(0xFF45299F),
                          AppColors.deepPurple,
                        ],
                        stops: [0, .44, 1],
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: CustomPaint(painter: _StartupBackdropPainter()),
                  ),
                  SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              SizedBox(
                                height: shortViewport
                                    ? 18
                                    : (compact ? 54 : 82),
                              ),
                              _StartupBrand(
                                reducedMotion: reducedMotion,
                                compact: shortViewport,
                              ),
                              SizedBox(
                                height: shortViewport ? 4 : (compact ? 12 : 18),
                              ),
                              _StartupDepartureScene(
                                key: const Key('startup-departure-scene'),
                                progress: phase.progress,
                                height: sceneHeight,
                                reducedMotion: reducedMotion,
                              ),
                              const SizedBox(height: 8),
                              _StartupStatusRail(
                                progress: phase.progress,
                                reducedMotion: reducedMotion,
                              ),
                              const Spacer(),
                              SizedBox(height: shortViewport ? 8 : 28),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StartupBrand extends StatelessWidget {
  const _StartupBrand({required this.reducedMotion, required this.compact});

  final bool reducedMotion;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 12),
          child: child,
        ),
      ),
      child: Column(
        children: [
          Container(
            key: const Key('startup-brand-mark'),
            width: compact ? 48 : 62,
            height: compact ? 48 : 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xE6FFFFFF), width: 1.6),
              color: const Color(0x18FFFFFF),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x302F55E7),
                  blurRadius: 24,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: const Icon(
              Icons.explore_rounded,
              size: 30,
              color: Colors.white,
            ),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(
            'Jelajah Nusantara',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontSize: compact ? 28 : 34,
              height: 1.03,
              letterSpacing: -1,
            ),
          ),
          SizedBox(height: compact ? 4 : 7),
          Text(
            'Setiap perjalanan menjadi bagian dari ceritamu',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFD9D4F6),
              fontSize: compact ? 12 : 14,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartupDepartureScene extends StatelessWidget {
  const _StartupDepartureScene({
    required this.progress,
    required this.height,
    required this.reducedMotion,
    super.key,
  });

  final double progress;
  final double height;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: reducedMotion ? 1 : progress),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => LayoutBuilder(
          builder: (context, constraints) {
            final trainWidth = (constraints.maxWidth * .72).clamp(260.0, 292.0);
            final trainHeight = trainWidth / (640 / 266);
            final arrival = Curves.easeOutCubic.transform(
              (value / .76).clamp(0.0, 1.0),
            );
            final trackY = constraints.maxHeight * .73;
            final trainLeft =
                (constraints.maxWidth - trainWidth) / 2 - 36 * (1 - arrival);
            final trainTop = trackY - trainHeight * .86;
            final ready = value >= .94;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    key: const Key('startup-scene-track'),
                    painter: _DepartureTrackPainter(progress: value),
                  ),
                ),
                Positioned(
                  left: trainLeft + trainWidth * .69,
                  top: trainTop + 12,
                  width: 92,
                  height: 72,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          (ready
                                  ? const Color(0xFFFFD970)
                                  : const Color(0xFFB9DDFF))
                              .withValues(alpha: ready ? .38 : .2),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  key: const Key('startup-train-hero'),
                  left: trainLeft,
                  top: trainTop,
                  width: trainWidth,
                  height: trainHeight,
                  child: _LoadingTrainArt(reducedMotion: reducedMotion),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: trackY + 30,
                  child: Center(
                    child: Container(
                      width: trainWidth * .8,
                      height: 20,
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          colors: [Color(0x4D0C062D), Colors.transparent],
                          radius: .72,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LoadingTrainArt extends StatelessWidget {
  const _LoadingTrainArt({required this.reducedMotion});

  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/loading/jelajah_loading_train.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        final ready = wasSynchronouslyLoaded || frame != null;
        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedOpacity(
              key: const Key('startup-train-fallback'),
              opacity: ready ? 0 : 1,
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 140),
              child: const CustomPaint(painter: _TrainFallbackPainter()),
            ),
            AnimatedOpacity(
              opacity: ready ? 1 : 0,
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (_, _, _) => const CustomPaint(
        key: Key('startup-train-error-fallback'),
        painter: _TrainFallbackPainter(),
      ),
    );
  }
}

class _StartupStatusRail extends StatelessWidget {
  const _StartupStatusRail({
    required this.progress,
    required this.reducedMotion,
  });

  final double progress;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: SizedBox(
        key: const Key('startup-status-rail'),
        width: double.infinity,
        height: 66,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: reducedMotion ? 1 : progress),
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => Column(
            children: [
              SizedBox(
                height: 24,
                child: CustomPaint(
                  size: const Size(double.infinity, 24),
                  painter: _StatusRailPainter(progress: value),
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Menyiapkan perjalananmu',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFFEAE7FF),
                  fontSize: 14,
                  letterSpacing: .15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupBackdropPainter extends CustomPainter {
  const _StartupBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final farMountain = Path()
      ..moveTo(0, size.height * .48)
      ..lineTo(size.width * .12, size.height * .39)
      ..lineTo(size.width * .24, size.height * .47)
      ..lineTo(size.width * .39, size.height * .34)
      ..lineTo(size.width * .55, size.height * .48)
      ..lineTo(size.width * .72, size.height * .37)
      ..lineTo(size.width, size.height * .5)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farMountain, Paint()..color = const Color(0x0FFFFFFF));

    final nearMountain = Path()
      ..moveTo(0, size.height * .57)
      ..lineTo(size.width * .18, size.height * .48)
      ..lineTo(size.width * .34, size.height * .58)
      ..lineTo(size.width * .56, size.height * .43)
      ..lineTo(size.width * .74, size.height * .57)
      ..lineTo(size.width * .9, size.height * .49)
      ..lineTo(size.width, size.height * .56)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearMountain, Paint()..color = const Color(0x1426186F));

    final landmarkPaint = Paint()..color = const Color(0x1FFFFFFF);
    final baseY = size.height * .63;
    canvas.drawRect(
      Rect.fromLTWH(size.width * .14, baseY - 54, 11, 54),
      landmarkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .14 - 6, baseY - 54)
        ..lineTo(size.width * .14 + 5.5, baseY - 72)
        ..lineTo(size.width * .14 + 17, baseY - 54)
        ..close(),
      landmarkPaint,
    );
    for (var index = 0; index < 3; index++) {
      final x = size.width * (.74 + index * .08);
      canvas.drawRect(
        Rect.fromLTWH(x, baseY - 30 - index * 8, 16, 30 + index * 8),
        landmarkPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 5, baseY - 30 - index * 8)
          ..lineTo(x + 8, baseY - 47 - index * 8)
          ..lineTo(x + 21, baseY - 30 - index * 8)
          ..close(),
        landmarkPaint,
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .68, size.width, size.height * .32),
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0x57200E64)],
            ).createShader(
              Rect.fromLTWH(
                0,
                size.height * .68,
                size.width,
                size.height * .32,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant _StartupBackdropPainter oldDelegate) => false;
}

class _DepartureTrackPainter extends CustomPainter {
  const _DepartureTrackPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final trackY = size.height * .73;
    final left = size.width * .025;
    final right = size.width * .975;
    final basePaint = Paint()
      ..color = const Color(0x9A090526)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(left, trackY + 7),
      Offset(right, trackY + 7),
      basePaint..strokeWidth = 16,
    );
    for (var index = 0; index < 17; index++) {
      final fraction = index / 16;
      final x = left + (right - left) * fraction;
      final halfWidth = 5 + fraction * 2;
      canvas.drawLine(
        Offset(x - halfWidth, trackY - 4),
        Offset(x + halfWidth, trackY + 20),
        Paint()
          ..color = const Color(0x596F68A6)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final offset in const [0.0, 12.0]) {
      canvas.drawLine(
        Offset(left, trackY + offset),
        Offset(right, trackY + offset),
        Paint()
          ..color = const Color(0x99C9D8FF)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(left, trackY + offset),
        Offset(left + (right - left) * progress.clamp(0, 1), trackY + offset),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF5E92FF), Color(0xFFF5FAFF)],
          ).createShader(Rect.fromLTWH(left, 0, right - left, size.height))
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DepartureTrackPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _StatusRailPainter extends CustomPainter {
  const _StatusRailPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 14.0;
    final y = size.height / 2;
    final width = size.width - padding * 2;
    canvas.drawLine(
      const Offset(padding, 12),
      Offset(size.width - padding, 12),
      Paint()
        ..color = const Color(0x4CFFFFFF)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(padding, y),
      Offset(padding + width * progress.clamp(0, 1), y),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7AA8FF), Color(0xFFFFFFFF)],
        ).createShader(Offset.zero & size)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final fraction in const [0.0, .5, 1.0]) {
      final reached = progress + .01 >= fraction;
      final destination = fraction == 1;
      final center = Offset(padding + width * fraction, y);
      if (reached) {
        canvas.drawCircle(
          center,
          destination ? 8 : 7,
          Paint()
            ..color =
                (destination && progress >= .94
                        ? const Color(0xFFFFD970)
                        : Colors.white)
                    .withValues(alpha: .18),
        );
      }
      canvas.drawCircle(
        center,
        destination ? 4.5 : 4,
        Paint()
          ..color = reached
              ? destination && progress >= .94
                    ? const Color(0xFFFFD970)
                    : Colors.white
              : const Color(0x667F72B5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StatusRailPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _TrainFallbackPainter extends CustomPainter {
  const _TrainFallbackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 640;
    final scaleY = size.height / 266;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 58, 584, 142),
      const Radius.circular(50),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFF7F9FF));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 87, 530, 60),
        const Radius.circular(24),
      ),
      Paint()..color = const Color(0xFF153879),
    );
    for (var index = 0; index < 7; index++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(58 + index * 62, 97, 48, 38),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF3979D0),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 164, 584, 21),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFF98138),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 185, 584, 27),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF2F55E7),
    );
    for (final x in const [118.0, 246.0, 438.0, 548.0]) {
      canvas.drawCircle(
        Offset(x, 214),
        19,
        Paint()..color = const Color(0xFF101B47),
      );
      canvas.drawCircle(
        Offset(x, 214),
        8,
        Paint()..color = const Color(0xFF6D83B8),
      );
    }
    canvas.drawCircle(
      const Offset(577, 132),
      8,
      Paint()..color = const Color(0xFFD7F4FF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrainFallbackPainter oldDelegate) => false;
}
