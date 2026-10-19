import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import 'rounded_info_card.dart';
import 'status_pill.dart';

class RewardCard extends StatelessWidget {
  const RewardCard({
    required this.title,
    required this.subtitle,
    required this.unlocked,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return RoundedInfoCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: unlocked ? AppColors.goldSurface : AppColors.softBlue,
                  borderRadius: AppRadii.compactCard,
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: unlocked ? AppColors.gold : AppColors.gray,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusPill(
                label: unlocked ? 'Unlocked' : 'Locked',
                icon: unlocked
                    ? Icons.check_circle_outline
                    : Icons.lock_outline,
                tone: unlocked ? StatusPillTone.reward : StatusPillTone.neutral,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
