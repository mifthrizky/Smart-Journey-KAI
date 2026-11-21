import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      backgroundColor: const Color(0xFFF7F9FE),
      body: Semantics(
        container: true,
        liveRegion: true,
        label: 'Memuat Jelajah Nusantara',
        child: ExcludeSemantics(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFF7F9FE),
                  gradient: RadialGradient(
                    center: Alignment(.82, -.68),
                    radius: 1.05,
                    colors: [Color(0xFFECE7FC), Color(0x00F7F9FE)],
                    stops: [0, .72],
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 740;
                    return SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 430),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                24,
                                compact ? 24 : 48,
                                24,
                                compact ? 20 : 32,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _StartupBrand(
                                    reducedMotion: reducedMotion,
                                    compact: compact,
                                  ),
                                  SizedBox(height: compact ? 18 : 28),
                                  _StartupDepartureScene(
                                    key: const Key('startup-departure-scene'),
                                    reducedMotion: reducedMotion,
                                    compact: compact,
                                    ready: phase == StartupLoadPhase.ready,
                                  ),
                                  SizedBox(height: compact ? 18 : 28),
                                  _StartupProgress(
                                    phase: phase,
                                    reducedMotion: reducedMotion,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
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
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
      child: Column(
        children: [
          Container(
            key: const Key('startup-brand-mark'),
            width: compact ? 50 : 58,
            height: compact ? 50 : 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF0ECFC),
              border: Border.all(color: const Color(0xFFD7CCF6)),
            ),
            child: const Icon(
              Icons.explore_rounded,
              size: 29,
              color: Color(0xFF6941D9),
            ),
          ),
          SizedBox(height: compact ? 12 : 16),
          Text(
            'Jelajah Nusantara',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: const Color(0xFF142B66),
              fontSize: compact ? 28 : 32,
              height: 1.08,
              letterSpacing: -.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Setiap perjalanan punya cerita',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF65739A),
              fontSize: compact ? 13 : 14,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartupDepartureScene extends StatefulWidget {
  const _StartupDepartureScene({
    required this.reducedMotion,
    required this.compact,
    required this.ready,
    super.key,
  });

  final bool reducedMotion;
  final bool compact;
  final bool ready;

  @override
  State<_StartupDepartureScene> createState() => _StartupDepartureSceneState();
}

class _StartupDepartureSceneState extends State<_StartupDepartureScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant _StartupDepartureScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) _syncMotion();
  }

  void _syncMotion() {
    if (widget.reducedMotion) {
      _floatController
        ..stop()
        ..value = .5;
    } else if (!_floatController.isAnimating) {
      _floatController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sceneHeight = widget.compact ? 270.0 : 310.0;
    return SizedBox(
      height: sceneHeight,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trainWidth = (constraints.maxWidth * .78).clamp(232.0, 286.0);
          final trainHeight = trainWidth / (1346 / 1168);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(
                child: CustomPaint(
                  key: Key('startup-lavender-accents'),
                  painter: _LoadingAccentPainter(),
                ),
              ),
              Positioned(
                bottom: 18,
                left: 18,
                right: 18,
                height: 34,
                child: const CustomPaint(painter: _MinimalRailPainter()),
              ),
              Positioned(
                bottom: 37,
                width: trainWidth * .72,
                height: 26,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [Color(0x24142B66), Color(0x00142B66)],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: (constraints.maxWidth - trainWidth) / 2 + 18,
                top: widget.compact ? 66 : 72,
                width: 68,
                height: 68,
                child: AnimatedOpacity(
                  opacity: widget.ready ? .58 : .3,
                  duration: widget.reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Color(0xFFFFD87A), Color(0x00FFD87A)],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _floatController,
                builder: (context, child) {
                  final offset = widget.reducedMotion
                      ? 0.0
                      : (_floatController.value * 5) - 2.5;
                  return Transform.translate(
                    offset: Offset(0, offset),
                    child: child,
                  );
                },
                child: SizedBox(
                  key: const Key('startup-train-hero'),
                  width: trainWidth,
                  height: trainHeight,
                  child: _LoadingTrainArt(reducedMotion: widget.reducedMotion),
                ),
              ),
            ],
          );
        },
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
      'assets/images/loading/cc300_loading.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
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
              child: const CustomPaint(painter: _Cc300FallbackPainter()),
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
        painter: _Cc300FallbackPainter(),
      ),
    );
  }
}

class _StartupProgress extends StatelessWidget {
  const _StartupProgress({required this.phase, required this.reducedMotion});

  final StartupLoadPhase phase;
  final bool reducedMotion;

  String get _label => switch (phase) {
    StartupLoadPhase.restoringGame => 'Memulihkan progres permainan',
    StartupLoadPhase.restoringJourney => 'Menyiapkan perjalananmu',
    StartupLoadPhase.warmingAssets => 'Menyiapkan tampilan',
    StartupLoadPhase.ready => 'Perjalanan siap',
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('startup-status-rail'),
      width: double.infinity,
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: phase.progress),
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 5,
                value: value,
                color: const Color(0xFF6941D9),
                backgroundColor: const Color(0xFFE3E7F2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: Text(
              _label,
              key: ValueKey(phase),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF52628A),
                fontSize: 13,
                letterSpacing: .05,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimalRailPainter extends CustomPainter {
  const _MinimalRailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final railPaint = Paint()
      ..color = const Color(0xFFCBD3E8)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final sleeperPaint = Paint()
      ..color = const Color(0xFFDAE0EF)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = 8.0; x < size.width - 8; x += 22) {
      canvas.drawLine(
        Offset(x - 5, size.height * .38),
        Offset(x + 5, size.height * .82),
        sleeperPaint,
      );
    }
    canvas.drawLine(
      Offset(0, size.height * .42),
      Offset(size.width, size.height * .42),
      railPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * .7),
      Offset(size.width, size.height * .7),
      railPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MinimalRailPainter oldDelegate) => false;
}

class _LoadingAccentPainter extends CustomPainter {
  const _LoadingAccentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final haloRect = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .48),
      width: size.width * .82,
      height: size.height * .7,
    );
    canvas.drawOval(
      haloRect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x247A56DF), Color(0x007A56DF)],
        ).createShader(haloRect),
    );

    final route = Path()
      ..moveTo(size.width * .09, size.height * .7)
      ..quadraticBezierTo(
        size.width * .28,
        size.height * .54,
        size.width * .34,
        size.height * .32,
      );
    canvas.drawPath(
      route,
      Paint()
        ..color = const Color(0x426941D9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    for (final point in [
      Offset(size.width * .09, size.height * .7),
      Offset(size.width * .2, size.height * .61),
      Offset(size.width * .34, size.height * .32),
    ]) {
      canvas.drawCircle(point, 3.5, Paint()..color = const Color(0x336941D9));
      canvas.drawCircle(point, 1.6, Paint()..color = const Color(0xFF8A68E3));
    }
  }

  @override
  bool shouldRepaint(covariant _LoadingAccentPainter oldDelegate) => false;
}

class _Cc300FallbackPainter extends CustomPainter {
  const _Cc300FallbackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final body = Path()
      ..moveTo(size.width * .3, size.height * .13)
      ..quadraticBezierTo(
        size.width * .5,
        size.height * .06,
        size.width * .7,
        size.height * .13,
      )
      ..quadraticBezierTo(
        size.width * .79,
        size.height * .2,
        size.width * .82,
        size.height * .67,
      )
      ..quadraticBezierTo(
        size.width * .79,
        size.height * .84,
        size.width * .65,
        size.height * .87,
      )
      ..lineTo(size.width * .35, size.height * .87)
      ..quadraticBezierTo(
        size.width * .21,
        size.height * .84,
        size.width * .18,
        size.height * .67,
      )
      ..quadraticBezierTo(
        size.width * .21,
        size.height * .2,
        size.width * .3,
        size.height * .13,
      )
      ..close();
    canvas.drawShadow(body, const Color(0x2E142B66), 16, true);
    canvas.drawPath(body, Paint()..color = const Color(0xFFF5F7FC));

    canvas.drawPath(
      Path()
        ..moveTo(size.width * .29, size.height * .16)
        ..quadraticBezierTo(
          size.width * .5,
          size.height * .09,
          size.width * .71,
          size.height * .16,
        ),
      Paint()
        ..color = const Color(0xFF6941D9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .025
        ..strokeCap = StrokeCap.round,
    );

    final windowPaint = Paint()..color = const Color(0xFF183C78);
    for (final left in [.27, .52]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * left,
            size.height * .25,
            size.width * .21,
            size.height * .22,
          ),
          Radius.circular(size.width * .045),
        ),
        windowPaint,
      );
    }
    for (final x in [.42, .58]) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * .35),
        size.width * .019,
        Paint()..color = const Color(0xFFDCEBFF),
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .28,
          size.height * .57,
          size.width * .44,
          size.height * .07,
        ),
        Radius.circular(size.width * .035),
      ),
      Paint()..color = const Color(0xFFDFE5F1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .2,
          size.height * .68,
          size.width * .6,
          size.height * .08,
        ),
        Radius.circular(size.width * .035),
      ),
      Paint()..color = const Color(0xFF6941D9),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .19,
          size.height * .76,
          size.width * .62,
          size.height * .075,
        ),
        Radius.circular(size.width * .035),
      ),
      Paint()..color = const Color(0xFFE5473E),
    );
    for (final x in [.28, .72]) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * .59),
        size.width * .035,
        Paint()..color = const Color(0xFFFFD87A),
      );
      canvas.drawCircle(
        Offset(size.width * x, size.height * .59),
        size.width * .017,
        Paint()..color = const Color(0xFFFFFADE),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Cc300FallbackPainter oldDelegate) => false;
}
