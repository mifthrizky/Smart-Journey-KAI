import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/rounded_info_card.dart';

class FoundationPage extends StatelessWidget {
  const FoundationPage({
    required this.title,
    required this.description,
    required this.icon,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: RoundedInfoCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.softBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 36, color: AppColors.kaiBlue),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FoundationStandalonePage extends StatelessWidget {
  const FoundationStandalonePage({
    required this.title,
    required this.description,
    required this.icon,
    this.dark = false,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? AppColors.white : AppColors.darkText;
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foreground, size: 64),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(color: foreground),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        foregroundColor: foreground,
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: dark,
      body: dark
          ? const DecoratedBox(
              decoration: BoxDecoration(gradient: AppGradients.achievement),
              child: SizedBox.expand(),
            )
          : content,
    ).withForeground(content, dark: dark);
  }
}

extension on Scaffold {
  Widget withForeground(Widget foreground, {required bool dark}) {
    if (!dark) return this;
    return Stack(
      children: [
        this,
        SafeArea(child: foreground),
      ],
    );
  }
}
