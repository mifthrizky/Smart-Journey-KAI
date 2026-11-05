import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    (label: 'Home', icon: Icons.home_outlined, active: Icons.home_rounded),
    (label: 'Train', icon: Icons.train_outlined, active: Icons.train_rounded),
    (
      label: 'Tiket',
      icon: Icons.confirmation_number_outlined,
      active: Icons.confirmation_number_rounded,
    ),
    (
      label: 'Jelajah',
      icon: Icons.explore_outlined,
      active: Icons.explore_rounded,
    ),
    (
      label: 'Account',
      icon: Icons.person_outline,
      active: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 10,
      shadowColor: const Color(0x1A2F55E7),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: List.generate(_destinations.length, (index) {
              final item = _destinations[index];
              final selected = index == selectedIndex;
              final color = selected ? AppColors.kaiBlue : AppColors.gray;
              return Expanded(
                child: Semantics(
                  selected: selected,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    key: Key('bottom-nav-$index'),
                    onTap: () => onDestinationSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxs,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            selected ? item.active : item.icon,
                            color: color,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: color,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: selected ? 36 : 0,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.kaiBlue,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
