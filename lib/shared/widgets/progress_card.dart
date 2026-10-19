import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'rounded_info_card.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.valueLabel,
    required this.progress,
    required this.caption,
    this.trailing,
    super.key,
  });

  final String title;
  final String valueLabel;
  final double progress;
  final String caption;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final normalizedProgress = progress.clamp(0.0, 1.0);
    return RoundedInfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      valueLabel,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(color: AppColors.navy),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            label: title,
            value: '${(normalizedProgress * 100).round()} percent',
            child: LinearProgressIndicator(
              value: normalizedProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(caption, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
