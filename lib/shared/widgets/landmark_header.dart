import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_spacing.dart';

class LandmarkHeader extends StatelessWidget {
  const LandmarkHeader({
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.height = 190,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: const BoxDecoration(
          gradient: AppGradients.header,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(painter: _LandmarkPainter()),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                  AppSpacing.pageHorizontal,
                  AppSpacing.xl,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(color: AppColors.white),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              subtitle!,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: const Color(0xD9FFFFFF)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandmarkPainter extends CustomPainter {
  const _LandmarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x1FFFFFFF);
    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.13, size.height * 0.56)
      ..lineTo(size.width * 0.22, size.height * 0.68)
      ..lineTo(size.width * 0.36, size.height * 0.42)
      ..lineTo(size.width * 0.50, size.height * 0.69)
      ..lineTo(size.width * 0.64, size.height * 0.50)
      ..lineTo(size.width * 0.78, size.height * 0.67)
      ..lineTo(size.width * 0.90, size.height * 0.39)
      ..lineTo(size.width, size.height * 0.60)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LandmarkPainter oldDelegate) => false;
}
