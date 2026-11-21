import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum RailLoadingVariant { startup, game }

class RailLoadingIndicator extends StatefulWidget {
  const RailLoadingIndicator({
    required this.variant,
    this.progress,
    this.label,
    super.key,
  });

  final RailLoadingVariant variant;
  final double? progress;
  final String? label;

  @override
  State<RailLoadingIndicator> createState() => _RailLoadingIndicatorState();
}

class _RailLoadingIndicatorState extends State<RailLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion == reducedMotion) {
      if (!_reducedMotion &&
          widget.progress == null &&
          !_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
      return;
    }
    _reducedMotion = reducedMotion;
    if (_reducedMotion) {
      _controller
        ..stop()
        ..value = .65;
    } else if (widget.progress == null) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controlledProgress = widget.progress;
    final child = controlledProgress == null
        ? AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final travel = _reducedMotion
                  ? .65
                  : .16 + Curves.easeInOut.transform(_controller.value) * .68;
              return _RailRoute(
                progress: travel,
                variant: widget.variant,
                label: widget.label,
              );
            },
          )
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: controlledProgress.clamp(0, 1)),
            duration: _reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => _RailRoute(
              progress: value,
              variant: widget.variant,
              label: widget.label,
            ),
          );

    if (widget.variant == RailLoadingVariant.startup) return child;
    return ColoredBox(
      color: const Color(0xFF17233D),
      child: Center(child: child),
    );
  }
}

class _RailRoute extends StatelessWidget {
  const _RailRoute({
    required this.progress,
    required this.variant,
    required this.label,
  });

  final double progress;
  final RailLoadingVariant variant;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final startup = variant == RailLoadingVariant.startup;
    final routeHeight = startup ? 176.0 : 104.0;
    final maxWidth = startup ? 360.0 : 280.0;
    final trainWidth = startup ? 150.0 : 112.0;
    final trainAspectRatio = startup ? 1346 / 1168 : 640 / 266;
    final trainHeight = trainWidth / trainAspectRatio;
    final trainAsset = startup
        ? 'assets/images/loading/cc300_loading.webp'
        : 'assets/images/loading/jelajah_loading_train.webp';

    return Semantics(
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: routeHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final point = _routePoint(
                      Size(constraints.maxWidth, routeHeight),
                      progress,
                    );
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RailRoutePainter(
                              progress: progress,
                              startup: startup,
                            ),
                          ),
                        ),
                        Positioned(
                          left: (point.dx - trainWidth * .55).clamp(
                            0,
                            constraints.maxWidth - trainWidth,
                          ),
                          top: (point.dy - trainHeight * .82).clamp(
                            0,
                            routeHeight - trainHeight,
                          ),
                          width: trainWidth,
                          height: trainHeight,
                          child: Image.asset(
                            trainAsset,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (label != null) ...[
                const SizedBox(height: 8),
                Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: startup
                        ? const Color(0xFF52628A)
                        : const Color(0xFFDCE7FF),
                    letterSpacing: .15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RailRoutePainter extends CustomPainter {
  const _RailRoutePainter({required this.progress, required this.startup});

  final double progress;
  final bool startup;

  @override
  void paint(Canvas canvas, Size size) {
    final route = _routePath(size);
    final metric = route.computeMetrics().first;
    final completed = metric.extractPath(0, metric.length * progress);
    final railBase = startup
        ? const Color(0xFFCBD3E8)
        : const Color(0x416C91D8);
    final sleeperColor = startup
        ? const Color(0xFFDAE0EF)
        : const Color(0x4C83A6E8);

    for (var step = .05; step < .98; step += .055) {
      final point = _routePoint(size, step);
      final tangent = _routeTangent(size, step);
      final length = tangent.distance;
      if (length == 0) continue;
      final normal = Offset(-tangent.dy / length, tangent.dx / length);
      canvas.drawLine(
        point - normal * 5,
        point + normal * 5,
        Paint()
          ..color = sleeperColor
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawPath(
      route,
      Paint()
        ..color = const Color(0x33040A2F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      route,
      Paint()
        ..color = railBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      completed,
      Paint()
        ..shader = LinearGradient(
          colors: startup
              ? const [Color(0xFF6941D9), Color(0xFF9A7FE7)]
              : const [Color(0xFF87B5FF), Color(0xFFFFFFFF)],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );

    for (final fraction in const [.05, .5, .95]) {
      final point = _routePoint(size, fraction);
      final reached = progress + .015 >= fraction;
      final destination = fraction == .95;
      final color = reached
          ? destination && progress >= .94
                ? const Color(0xFFFFD970)
                : startup
                ? const Color(0xFF6941D9)
                : const Color(0xFFFFFFFF)
          : startup
          ? const Color(0xFFBCC5DD)
          : const Color(0x666D84B7);
      if (reached) {
        canvas.drawCircle(
          point,
          destination ? 9 : 7,
          Paint()..color = color.withValues(alpha: .18),
        );
      }
      canvas.drawCircle(point, destination ? 5 : 4, Paint()..color = color);
      canvas.drawCircle(
        point,
        destination ? 2 : 1.6,
        Paint()
          ..color = reached
              ? startup
                    ? const Color(0xFFF7F9FE)
                    : AppColors.deepPurple
              : color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RailRoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.startup != startup;
}

Path _routePath(Size size) {
  final start = Offset(18, size.height * .72);
  final control = Offset(size.width * .5, size.height * .12);
  final end = Offset(size.width - 18, size.height * .64);
  return Path()
    ..moveTo(start.dx, start.dy)
    ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
}

Offset _routePoint(Size size, double progress) {
  final t = progress.clamp(0.0, 1.0);
  final start = Offset(18, size.height * .72);
  final control = Offset(size.width * .5, size.height * .12);
  final end = Offset(size.width - 18, size.height * .64);
  final inverse = 1 - t;
  return start * (inverse * inverse) +
      control * (2 * inverse * t) +
      end * (t * t);
}

Offset _routeTangent(Size size, double progress) {
  final t = progress.clamp(0.0, 1.0);
  final start = Offset(18, size.height * .72);
  final control = Offset(size.width * .5, size.height * .12);
  final end = Offset(size.width - 18, size.height * .64);
  return (control - start) * (2 * (1 - t)) + (end - control) * (2 * t);
}
