import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SectionTitleRow extends StatelessWidget {
  const SectionTitleRow({
    required this.title,
    this.trailingLabel,
    this.onTrailingTap,
    super.key,
  });

  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        if (trailingLabel != null)
          TextButton.icon(
            onPressed: onTrailingTap,
            label: Text(trailingLabel!),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right_rounded),
            style: TextButton.styleFrom(foregroundColor: AppColors.kaiBlue),
          ),
      ],
    );
  }
}
