import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/primary_gradient_button.dart';

class AchievementScreen extends ConsumerStatefulWidget {
  const AchievementScreen({super.key});

  @override
  ConsumerState<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends ConsumerState<AchievementScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _motionStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, .24, curve: Curves.easeOut),
    );
    _slide = Tween(begin: const Offset(0, .035), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .30, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionStarted) return;
    _motionStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);
    final distance = state.isJourneyComplete ? state.distanceKm : 942;
    final progress = (distance / 1000).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFF17156E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _AchievementBackground(animation: _controller),
          ExcludeSemantics(
            child: CustomPaint(
              painter: _CelebrationParticlesPainter(_controller),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          _TopBar(
                            onClose: () => context.go(AppRoutes.jelajahPath),
                          ),
                          const SizedBox(height: 18),
                          const _CompletionPill(),
                          const SizedBox(height: 8),
                          Text(
                            '${state.journey.originCity} → ${state.journey.destinationCity} · ${state.journey.serviceLabel}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: const Color(0xFFBEB9ED)),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'ACHIEVEMENT UNLOCKED',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: const Color(0xFFFFD86C),
                                  fontSize: 18,
                                  letterSpacing: .4,
                                ),
                          ),
                          const SizedBox(height: 16),
                          _MedallionEntrance(animation: _controller),
                          const SizedBox(height: 14),
                          Text(
                            'Yogyakarta Explorer',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(
                                  color: AppColors.white,
                                  fontSize: 34,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'A new city. A new story.',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.white,
                                  fontSize: 18,
                                ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Your journey to Yogyakarta is now part of your story.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: const Color(0xFFC4C0EB)),
                          ),
                          const SizedBox(height: 18),
                          _StageReveal(
                            animation: _controller,
                            begin: .46,
                            end: .70,
                            child: _ContributionCard(
                              rewardKm: state.journey.distanceRewardKm,
                              animation: _controller,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _StageReveal(
                            animation: _controller,
                            begin: .58,
                            end: .80,
                            child: _NextMilestoneCard(
                              distance: distance,
                              progress: progress,
                              animation: _controller,
                              startingDistance:
                                  distance - state.journey.distanceRewardKm,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _StageReveal(
                            animation: _controller,
                            begin: .70,
                            end: .90,
                            child: _RewardUnlockedCard(
                              onTap: () => _showRewards(context),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _StageReveal(
                            animation: _controller,
                            begin: .78,
                            end: .96,
                            child: SizedBox(
                              width: double.infinity,
                              child: PrimaryGradientButton(
                                label: 'VIEW MY REWARDS',
                                trailingIcon: Icons.arrow_forward_rounded,
                                onPressed: () => _showRewards(context),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextButton.icon(
                            onPressed: () => _acknowledgeShare(context),
                            icon: const Icon(
                              Icons.share_outlined,
                              color: AppColors.white,
                            ),
                            label: Text(
                              'Share this milestone',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.white),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(color: Color(0x556F75C8)),
                              ),
                              const SizedBox(width: 14),
                              Flexible(
                                child: Text(
                                  'Every journey brings a new discovery.',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: const Color(0xFFC4C0EB),
                                      ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Divider(color: Color(0x556F75C8)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 2),
          ),
          child: const Icon(
            Icons.explore_rounded,
            color: AppColors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Jelajah Nusantara',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.white,
              fontSize: 19,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Close achievement',
          onPressed: onClose,
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.white,
            size: 31,
          ),
        ),
      ],
    );
  }
}

class _CompletionPill extends StatelessWidget {
  const _CompletionPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: AppRadii.chip,
        border: Border.all(color: const Color(0x55FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.train_rounded, color: AppColors.white, size: 21),
          const SizedBox(width: 10),
          Text(
            'JOURNEY COMPLETED',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.white,
              letterSpacing: .6,
            ),
          ),
        ],
      ),
    );
  }
}

class _YogyakartaMedallion extends StatelessWidget {
  const _YogyakartaMedallion();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yogyakarta Explorer achievement medallion',
      child: SizedBox(
        width: 252,
        height: 238,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/achievement/yogyakarta_medallion.png',
              fit: BoxFit.contain,
            ),
            Positioned(
              bottom: 61,
              left: 50,
              right: 50,
              height: 30,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'YOGYAKARTA\nEXPLORER',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF4E2B00),
                      height: .90,
                      fontSize: 11,
                      letterSpacing: .25,
                      shadows: const [
                        Shadow(color: Color(0x66FFF4C2), blurRadius: 1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedallionEntrance extends StatelessWidget {
  const _MedallionEntrance({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final entrance = CurvedAnimation(
      parent: animation,
      curve: const Interval(.14, .46, curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: entrance,
      child: const _YogyakartaMedallion(),
      builder: (context, child) {
        final value = entrance.value;
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.rotate(
            angle: (1 - value) * -.055,
            child: Transform.scale(scale: .70 + value * .30, child: child),
          ),
        );
      },
    );
  }
}

class _StageReveal extends StatelessWidget {
  const _StageReveal({
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
  });

  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reveal = CurvedAnimation(
      parent: animation,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: reveal,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .10),
          end: Offset.zero,
        ).animate(reveal),
        child: child,
      ),
    );
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({required this.rewardKm, required this.animation});

  final int rewardKm;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0x192F55E7),
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0x668B83E8)),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0x224F7DFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.train_rounded,
              color: Color(0xFFCCD6FF),
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final value = Curves.easeOutCubic.transform(
                      const Interval(.42, .68).transform(animation.value),
                    );
                    return Text(
                      '+${(rewardKm * value).round()} KM',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            color: const Color(0xFFFFD76B),
                            fontSize: 34,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    );
                  },
                ),
                Text(
                  'Added to your exploration journey',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 10),
                const Divider(color: Color(0x334F76D8), height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFFD4DDFF),
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Jakarta  →  Yogyakarta',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: AppColors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextMilestoneCard extends StatelessWidget {
  const _NextMilestoneCard({
    required this.distance,
    required this.progress,
    required this.animation,
    required this.startingDistance,
  });

  final int distance;
  final double progress;
  final Animation<double> animation;
  final int startingDistance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = Curves.easeOutCubic.transform(
          const Interval(.54, .80).transform(animation.value),
        );
        final animatedDistance =
            startingDistance + ((distance - startingDistance) * value).round();
        final animatedProgress =
            (startingDistance / 1000) +
            (progress - startingDistance / 1000) * value;
        final remaining = math.max(0, 1000 - animatedDistance);
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0x8A111754),
            borderRadius: AppRadii.card,
            border: Border.all(color: const Color(0x556F75C8)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR NEXT MILESTONE',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFFB9B7E0),
                        letterSpacing: .5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$animatedDistance / 1,000 KM',
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: AppColors.white,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                    Text(
                      'Only $remaining KM to Island Voyager',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            label:
                                '${(progress * 100).round()} percent to Island Voyager',
                            child: ClipRRect(
                              borderRadius: AppRadii.chip,
                              child: LinearProgressIndicator(
                                value: animatedProgress,
                                minHeight: 10,
                                backgroundColor: const Color(0xFF364488),
                                valueColor: const AlwaysStoppedAnimation(
                                  Color(0xFF4383FF),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${(animatedProgress * 100).round()}%',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppColors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF8995B8),
                  border: Border.all(color: const Color(0xFFC8D0E2), width: 4),
                ),
                child: const Icon(
                  Icons.terrain_rounded,
                  color: Color(0xFFE0E5EF),
                  size: 36,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RewardUnlockedCard extends StatelessWidget {
  const _RewardUnlockedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadii.card,
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3D5),
                  borderRadius: AppRadii.compactCard,
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: Color(0xFFA66D00),
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REWARD UNLOCKED',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF77829D),
                        letterSpacing: .4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Free Meal Voucher',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF111644),
                      ),
                    ),
                    Text(
                      'Available in My Rewards',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.goldSurface,
                  borderRadius: AppRadii.chip,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 17,
                      color: Color(0xFF9A6500),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Unlocked',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF9A6500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementBackground extends StatelessWidget {
  const _AchievementBackground({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = Curves.easeOut.transform(
          const Interval(0, .30).transform(animation.value),
        );
        return Transform.scale(
          scale: 1.035 - value * .035,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/achievement/achievement_scene.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x2B11145F),
                  Color(0x101D176D),
                  Color(0x66101561),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationParticlesPainter extends CustomPainter {
  _CelebrationParticlesPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final burst = const Interval(
      .18,
      .48,
      curve: Curves.easeOut,
    ).transform(animation.value);
    if (burst <= 0 || burst >= 1) return;
    final opacity = math.sin(burst * math.pi).clamp(0.0, 1.0);
    final origin = Offset(size.width * .5, size.height * .29);
    final paint = Paint()..color = const Color(0xFFFFD86C);

    for (var index = 0; index < 22; index++) {
      final angle = index * (math.pi * 2 / 22) + (index % 3) * .08;
      final distance = (34 + (index % 5) * 17) * burst;
      final point =
          origin + Offset(math.cos(angle), math.sin(angle)) * distance;
      paint.color = Color.fromRGBO(255, 216, 108, opacity * .88);
      final radius = 1.4 + (index % 3) * .75;
      canvas.drawCircle(point, radius, paint);
      if (index % 4 == 0) {
        canvas.drawLine(
          point.translate(-radius * 2, 0),
          point.translate(radius * 2, 0),
          paint..strokeWidth = 1.2,
        );
        canvas.drawLine(
          point.translate(0, -radius * 2),
          point.translate(0, radius * 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationParticlesPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

void _showRewards(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.goldSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: Color(0xFFA66D00),
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Free Meal Voucher',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Unlocked for this demo session. The complete rewards wallet is outside the supplied reference scope.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          const Chip(
            avatar: Icon(Icons.check_circle_rounded, color: AppColors.success),
            label: Text('Ready to redeem'),
          ),
        ],
      ),
    ),
  );
}

void _acknowledgeShare(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Share preview prepared for the pitching prototype.'),
    ),
  );
}
