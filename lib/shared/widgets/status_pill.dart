import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';

enum StatusPillTone { primary, success, reward, neutral }

class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.icon,
    this.tone = StatusPillTone.primary,
    super.key,
  });

  final String label;
  final IconData? icon;
  final StatusPillTone tone;

  (Color, Color) get _colors => switch (tone) {
    StatusPillTone.primary => (AppColors.softBlue, AppColors.kaiBlue),
    StatusPillTone.success => (AppColors.successSurface, AppColors.success),
    StatusPillTone.reward => (AppColors.goldSurface, AppColors.gold),
    StatusPillTone.neutral => (const Color(0xFFF3F4F6), AppColors.gray),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors;
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadii.chip,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
