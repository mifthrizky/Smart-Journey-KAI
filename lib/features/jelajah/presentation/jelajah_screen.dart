import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/mock/mock_achievements.dart';
import '../../../data/models/achievement.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/section_title_row.dart';

const _badgeAssets = <String, String>{
  'first-tracks': 'assets/images/jelajah/badges/first_tracks.png',
  'java-pathfinder': 'assets/images/jelajah/badges/java_pathfinder.png',
  'island-voyager': 'assets/images/jelajah/badges/island_voyager.png',
  'nusantara-master': 'assets/images/jelajah/badges/nusantara_master.png',
};

const _exploreAssets = <String, String>{
  'West Java Explorer': 'assets/images/jelajah/explore/west_java.png',
  'Mudik Journey': 'assets/images/jelajah/explore/mudik_journey.png',
  'Hidden': 'assets/images/jelajah/explore/hidden.png',
};

class JelajahScreen extends ConsumerWidget {
  const JelajahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoControllerProvider);
    final controller = ref.read(demoControllerProvider.notifier);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      color: AppColors.white,
      child: CustomScrollView(
        key: const PageStorageKey('jelajah-scroll'),
        slivers: [
          SliverToBoxAdapter(
            child: _JelajahHeader(onMore: () => _showAbout(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              16,
              AppSpacing.pageHorizontal,
              AppSpacing.xl,
            ),
            sliver: SliverList.list(
              children: [
                _CategoryTabs(
                  selected: state.jelajahCategory,
                  onSelected: controller.selectJelajahCategory,
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(.035, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: state.jelajahCategory == JelajahCategory.distance
                      ? _DistanceContent(
                          key: const ValueKey('distance'),
                          state: state,
                        )
                      : _CategoryContent(
                          key: ValueKey(state.jelajahCategory),
                          category: state.jelajahCategory,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DistanceContent extends StatelessWidget {
  const _DistanceContent({super.key, required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SoftReveal(delay: 0, child: _ExplorerHero(state: state)),
        const SizedBox(height: AppSpacing.lg),
        SectionTitleRow(
          title: 'Explore More',
          trailingLabel: 'See all',
          onTrailingTap: () => _showExploreOverview(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SoftReveal(
          delay: 60,
          child: _ExploreRail(
            onOpen: (title) => _showExploreCard(context, title),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionTitleRow(
          title: 'Milestones',
          trailingLabel: state.isJourneyComplete
              ? '2 of 4 earned'
              : '1 of 4 earned',
        ),
        const SizedBox(height: AppSpacing.sm),
        _SoftReveal(delay: 100, child: _MilestonePanel(state: state)),
        const SizedBox(height: AppSpacing.lg),
        _SoftReveal(
          delay: 140,
          child: _YogyakartaStage(
            available: state.areGamesAvailable,
            onTap: () => _showStage(context, state),
          ),
        ),
      ],
    );
  }
}

class _SoftReveal extends StatelessWidget {
  const _SoftReveal({required this.child, required this.delay});

  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 430 + delay),
      curve: Interval(delay / (430 + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _JelajahHeader extends StatelessWidget {
  const _JelajahHeader({required this.onMore});

  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 166,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home/home_header_scene.png',
            fit: BoxFit.cover,
            alignment: const Alignment(.42, .35),
            excludeFromSemantics: true,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xD94120B8),
                  Color(0xA25835D7),
                  Color(0x5C251066),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 17, 12, 20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.explore_rounded,
                      color: AppColors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Jelajah Nusantara',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: AppColors.white,
                                  fontSize: 27,
                                ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Every kilometre tells a story',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: const Color(0xFFE4DEFF)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'About Jelajah Nusantara',
                    onPressed: onMore,
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: AppColors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({required this.selected, required this.onSelected});

  final JelajahCategory selected;
  final ValueChanged<JelajahCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F8),
        borderRadius: AppRadii.chip,
        border: Border.all(color: const Color(0xFFE3E8F2)),
      ),
      child: Row(
        children: JelajahCategory.values.map((category) {
          final active = category == selected;
          final label = switch (category) {
            JelajahCategory.distance => 'Distance',
            JelajahCategory.cities => 'Cities',
            JelajahCategory.events => 'Events',
            JelajahCategory.hidden => 'Hidden',
          };
          return Expanded(
            child: Semantics(
              selected: active,
              button: true,
              child: InkWell(
                onTap: () => onSelected(category),
                borderRadius: AppRadii.chip,
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  constraints: const BoxConstraints(minHeight: 45),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: active
                        ? const LinearGradient(
                            colors: [Color(0xFF3268F4), Color(0xFF5143E2)],
                          )
                        : null,
                    borderRadius: AppRadii.chip,
                    boxShadow: active
                        ? const [
                            BoxShadow(
                              color: Color(0x33365EEA),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: active
                            ? AppColors.white
                            : const Color(0xFF74819E),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ExplorerHero extends StatelessWidget {
  const _ExplorerHero({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final completed = state.isJourneyComplete;
    final target = completed
        ? MockAchievements.islandVoyagerTargetKm
        : MockAchievements.javaPathfinderTargetKm;
    final progress = (state.distanceKm / target).clamp(0.0, 1.0);
    final remaining = math.max(0, target - state.distanceKm);
    final badgeId = completed ? 'island-voyager' : 'java-pathfinder';
    final title = completed ? 'ISLAND VOYAGER' : 'JAVA PATHFINDER';
    final reward = completed
        ? 'Reward: Free Meal'
        : 'Reward: Priority Boarding';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF081B53), Color(0xFF183886), Color(0xFF3C35C7)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        borderRadius: AppRadii.card,
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D2F55E7),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 340;
          return Column(
            children: [
              Row(
                children: [
                  _ProgressMedallion(
                    progress: progress,
                    badgeId: badgeId,
                    compact: compact,
                  ),
                  SizedBox(width: compact ? 10 : 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: const Color(0xFFCBD5FF),
                                fontSize: 12,
                                letterSpacing: .7,
                              ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${state.distanceKm} / $target KM',
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(
                                  color: AppColors.white,
                                  fontSize: compact ? 26 : 31,
                                ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$remaining KM remaining',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: const Color(0xFFD3DCFF)),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE29A),
                            borderRadius: AppRadii.chip,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFF9B6500),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  reward,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: const Color(0xFF805900),
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Divider(color: Color(0x446E8FE8), height: 1),
              const SizedBox(height: 11),
              Row(
                children: [
                  const Icon(
                    Icons.train_rounded,
                    color: Color(0xFFC3CFFF),
                    size: 24,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      completed
                          ? 'Yogyakarta added +${state.journey.distanceRewardKm} KM to your story'
                          : 'Your Jakarta → Yogyakarta trip adds +${state.journey.distanceRewardKm} KM',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFD6DEFF),
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressMedallion extends StatelessWidget {
  const _ProgressMedallion({
    required this.progress,
    required this.badgeId,
    required this.compact,
  });

  final double progress;
  final String badgeId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 110.0 : 126.0;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '${(progress * 100).round()} percent toward next milestone',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 8,
                  backgroundColor: const Color(0xFF53699B),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF45A1FF)),
                  strokeCap: StrokeCap.round,
                ),
              ),
              _AchievementBadge(
                id: badgeId,
                status: AchievementStatus.inProgress,
                size: size - 16,
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xE80A1842),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    '${(value * 100).round()}%',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: AppColors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({
    required this.id,
    required this.status,
    required this.size,
  });

  final String id;
  final AchievementStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      _badgeAssets[id]!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
    final locked = status == AchievementStatus.locked;
    return Semantics(
      label: locked ? 'Locked achievement badge' : 'Achievement badge',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: locked ? .48 : 1,
              child: locked
                  ? ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        .25,
                        .5,
                        .25,
                        0,
                        0,
                        .25,
                        .5,
                        .25,
                        0,
                        0,
                        .25,
                        .5,
                        .25,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
                      child: image,
                    )
                  : image,
            ),
            if (locked)
              Container(
                width: size * .3,
                height: size * .3,
                decoration: const BoxDecoration(
                  color: Color(0xDD263556),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_rounded,
                  color: AppColors.white,
                  size: size * .17,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExploreRail extends StatelessWidget {
  const _ExploreRail({required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 205,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          _ExploreCard(
            width: 212,
            title: 'West Java Explorer',
            subtitle: 'Jakarta · Bandung · Cirebon',
            footer: '3 / 4 cities',
            asset: _exploreAssets['West Java Explorer']!,
            accent: const Color(0xFF2878C8),
            onTap: () => onOpen('West Java Explorer'),
          ),
          const SizedBox(width: 12),
          _ExploreCard(
            width: 184,
            title: 'Mudik Journey',
            subtitle: 'Limited edition story',
            footer: '12 days left',
            asset: _exploreAssets['Mudik Journey']!,
            accent: const Color(0xFFB85025),
            badge: 'LIMITED',
            onTap: () => onOpen('Mudik Journey'),
          ),
          const SizedBox(width: 12),
          _ExploreCard(
            width: 166,
            title: 'Hidden',
            subtitle: 'Follow the dawn clue',
            footer: '1 clue found',
            asset: _exploreAssets['Hidden']!,
            accent: const Color(0xFF6845B8),
            onTap: () => onOpen('Hidden'),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.footer,
    required this.asset,
    required this.accent,
    required this.onTap,
    this.badge,
  });

  final double width;
  final String title;
  final String subtitle;
  final String footer;
  final String asset;
  final Color accent;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadii.card,
              border: Border.all(color: const Color(0xFFDCE5F4)),
              boxShadow: AppShadows.softCard,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Image.asset(
                          asset,
                          height: 86,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE6D1),
                          borderRadius: AppRadii.chip,
                        ),
                        child: Text(
                          badge!,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: const Color(0xFFAA4A1B),
                                fontSize: 9,
                              ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF7180A0),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  footer,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MilestonePanel extends StatelessWidget {
  const _MilestonePanel({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFDCE5F4)),
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        children: MockAchievements.milestones.asMap().entries.map((entry) {
          final milestone = entry.value;
          var status = milestone.status;
          if (state.isJourneyComplete && milestone.id == 'java-pathfinder') {
            status = AchievementStatus.earned;
          }
          if (state.isJourneyComplete && milestone.id == 'island-voyager') {
            status = AchievementStatus.inProgress;
          }
          return _MilestoneRow(
            achievement: milestone,
            status: status,
            currentKm: state.distanceKm,
            last: entry.key == MockAchievements.milestones.length - 1,
            onTap: () =>
                _showMilestone(context, milestone, status, state.distanceKm),
          );
        }).toList(),
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.achievement,
    required this.status,
    required this.currentKm,
    required this.last,
    required this.onTap,
  });

  final Achievement achievement;
  final AchievementStatus status;
  final int currentKm;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final target = achievement.targetKm ?? 1;
    final progress = (currentKm / target).clamp(0.0, 1.0);
    return InkWell(
      onTap: onTap,
      borderRadius: last
          ? const BorderRadius.vertical(bottom: Radius.circular(22))
          : BorderRadius.zero,
      child: Container(
        constraints: const BoxConstraints(minHeight: 91),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: Color(0xFFE6EBF4))),
        ),
        child: Row(
          children: [
            _AchievementBadge(id: achievement.id, status: status, size: 68),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.name,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF6C82BC),
                      height: 1.2,
                    ),
                  ),
                  if (status == AchievementStatus.inProgress) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: AppRadii.chip,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: const Color(0xFFE8EDFA),
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.kaiBlue,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 7),
            _MilestoneStatus(status: status),
          ],
        ),
      ),
    );
  }
}

class _MilestoneStatus extends StatelessWidget {
  const _MilestoneStatus({required this.status});

  final AchievementStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, bg, fg) = switch (status) {
      AchievementStatus.earned => (
        'Done',
        Icons.check_rounded,
        AppColors.successSurface,
        AppColors.success,
      ),
      AchievementStatus.inProgress => (
        'Active',
        Icons.timelapse_rounded,
        AppColors.softBlue,
        AppColors.kaiBlue,
      ),
      AchievementStatus.locked => (
        'Locked',
        Icons.lock_rounded,
        const Color(0xFFF0F3F8),
        const Color(0xFF7887A4),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.chip),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class _YogyakartaStage extends StatelessWidget {
  const _YogyakartaStage({required this.available, required this.onTap});

  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Ink(
          height: 128,
          decoration: BoxDecoration(
            color: const Color(0xFF31217B),
            borderRadius: AppRadii.card,
            boxShadow: AppShadows.softCard,
          ),
          child: ClipRRect(
            borderRadius: AppRadii.card,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.flip(
                  flipX: true,
                  child: Image.asset(
                    'assets/images/home/jelajah_promo_train.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    excludeFromSemantics: true,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x00111A56),
                        Color(0xC928176F),
                        Color(0xF4392185),
                      ],
                      stops: [0, .5, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(122, 14, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Yogyakarta Stage',
                                maxLines: 1,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: AppColors.white,
                                      fontSize: 18,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              available
                                  ? 'Play two mini-games during your journey'
                                  : 'Start a journey to play',
                              maxLines: 2,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: const Color(0xFFE9E3FF),
                                    height: 1.25,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Color(0x33FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          available
                              ? Icons.play_arrow_rounded
                              : Icons.lock_rounded,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryContent extends StatelessWidget {
  const _CategoryContent({super.key, required this.category});

  final JelajahCategory category;

  @override
  Widget build(BuildContext context) {
    return switch (category) {
      JelajahCategory.cities => const _CitiesContent(),
      JelajahCategory.events => const _EventsContent(),
      JelajahCategory.hidden => const _HiddenContent(),
      JelajahCategory.distance => const SizedBox.shrink(),
    };
  }
}

class _CitiesContent extends StatelessWidget {
  const _CitiesContent();

  @override
  Widget build(BuildContext context) {
    const cities = [
      ('Jakarta', 'Gambir · Starting point', true),
      ('Bandung', 'Mountain rail story', true),
      ('Cirebon', 'Coastal heritage stop', true),
      ('Tasikmalaya', 'Complete another West Java trip', false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryIntro(
          title: 'Cities discovered',
          subtitle: 'Your railway atlas grows with every local story.',
          stat: '3 cities',
          asset: _exploreAssets['West Java Explorer']!,
        ),
        const SizedBox(height: 14),
        ...cities.map(
          (city) =>
              _CityTile(name: city.$1, detail: city.$2, discovered: city.$3),
        ),
      ],
    );
  }
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.name,
    required this.detail,
    required this.discovered,
  });

  final String name;
  final String detail;
  final bool discovered;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.compactCard,
        border: Border.all(color: const Color(0xFFE0E7F2)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: discovered ? AppColors.softBlue : const Color(0xFFF1F3F7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              discovered ? Icons.location_city_rounded : Icons.lock_rounded,
              color: discovered ? AppColors.kaiBlue : const Color(0xFF8995AA),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                ),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF73809A),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            discovered
                ? Icons.check_circle_rounded
                : Icons.chevron_right_rounded,
            color: discovered ? AppColors.success : const Color(0xFF9AA5B9),
          ),
        ],
      ),
    );
  }
}

class _EventsContent extends StatelessWidget {
  const _EventsContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryIntro(
          title: 'Seasonal journeys',
          subtitle: 'Collect limited railway stories while they are active.',
          stat: '1 active',
          asset: _exploreAssets['Mudik Journey']!,
        ),
        const SizedBox(height: 14),
        _FeatureCard(
          asset: _exploreAssets['Mudik Journey']!,
          chip: 'LIMITED EDITION',
          title: 'Mudik Journey',
          body:
              'A festive homecoming trail through Java. Demo countdown is static.',
          footer: '12 days remaining',
          onTap: () => _showExploreCard(context, 'Mudik Journey'),
        ),
      ],
    );
  }
}

class _HiddenContent extends StatelessWidget {
  const _HiddenContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryIntro(
          title: 'Hidden stories',
          subtitle:
              'Small clues reveal secret milestones without spoiling the reward.',
          stat: '2 clues',
          asset: _exploreAssets['Hidden']!,
        ),
        const SizedBox(height: 14),
        _FeatureCard(
          asset: _exploreAssets['Hidden']!,
          chip: 'CLUE 01',
          title: 'Before the city wakes',
          body:
              'Begin a journey before sunrise and watch the first light from the train.',
          footer: 'Secret milestone · reward hidden',
          onTap: () => _showExploreCard(context, 'Hidden'),
        ),
        const SizedBox(height: 10),
        const _LockedClue(),
      ],
    );
  }
}

class _CategoryIntro extends StatelessWidget {
  const _CategoryIntro({
    required this.title,
    required this.subtitle,
    required this.stat,
    required this.asset,
  });

  final String title;
  final String subtitle;
  final String stat;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF1F5FF), Color(0xFFFAF7FF)],
        ),
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFDDE5F5)),
      ),
      child: Row(
        children: [
          Image.asset(asset, width: 90, height: 90, fit: BoxFit.contain),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF687CAC),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stat,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.royalPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.asset,
    required this.chip,
    required this.title,
    required this.body,
    required this.footer,
    required this.onTap,
  });

  final String asset;
  final String chip;
  final String title;
  final String body;
  final String footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: AppRadii.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadii.card,
            border: Border.all(color: const Color(0xFFDDE5F2)),
            boxShadow: AppShadows.softCard,
          ),
          child: Row(
            children: [
              Image.asset(asset, width: 88, height: 88, fit: BoxFit.contain),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE8D5),
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        chip,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFAA4A1B),
                          letterSpacing: .5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: AppColors.navy),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF73809A),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      footer,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.kaiBlue,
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

class _LockedClue extends StatelessWidget {
  const _LockedClue();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F8),
        borderRadius: AppRadii.compactCard,
        border: Border.all(color: const Color(0xFFE1E5EC)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, color: Color(0xFF8995AA)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Clue 02 appears after another intercity route.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF66748F)),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showPremiumSheet(BuildContext context, {required Widget child}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * .88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 11),
          Container(
            width: 46,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFD6DCE7),
              borderRadius: AppRadii.chip,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 17, 22, 28),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}

void _showAbout(BuildContext context) => _showPremiumSheet(
  context,
  child: _SheetColumn(
    hero: ClipRRect(
      borderRadius: AppRadii.card,
      child: SizedBox(
        height: 126,
        width: double.infinity,
        child: Image.asset(
          'assets/images/home/home_header_scene.png',
          fit: BoxFit.cover,
        ),
      ),
    ),
    chip: 'LOCAL DEMO',
    title: 'Jelajah Nusantara',
    body:
        'Turn every rail journey into distance, city, event, and hidden-story milestones. Progress in this pitching prototype is stored only for the current app session.',
  ),
);

void _showExploreOverview(BuildContext context) => _showPremiumSheet(
  context,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Explore more',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(color: AppColors.navy),
      ),
      const SizedBox(height: 6),
      Text(
        'Regional stories waiting across the archipelago.',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF687792)),
      ),
      const SizedBox(height: 18),
      ..._exploreAssets.entries.map(
        (entry) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Image.asset(entry.value, width: 60, height: 60),
          title: Text(entry.key),
          subtitle: Text(
            entry.key == 'Mudik Journey'
                ? 'Limited event · 12 days left'
                : entry.key == 'Hidden'
                ? 'Secret clue · reward hidden'
                : '3 of 4 cities discovered',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            Navigator.of(context).pop();
            _showExploreCard(context, entry.key);
          },
        ),
      ),
    ],
  ),
);

void _showExploreCard(BuildContext context, String title) {
  final (chip, body, progress, progressLabel) = switch (title) {
    'West Java Explorer' => (
      'CITY COLLECTION',
      'Discover four connected cities across West Java. Jakarta, Bandung, and Cirebon are already part of your railway atlas.',
      .75,
      '3 of 4 cities',
    ),
    'Mudik Journey' => (
      'LIMITED EDITION',
      'A festive homecoming story available in this deterministic local demo. The countdown is illustrative, not live.',
      .4,
      '12 days remaining',
    ),
    _ => (
      'SECRET CLUE',
      'Begin a journey before sunrise. The milestone name and reward stay hidden until the clue is completed.',
      .5,
      '1 of 2 clues',
    ),
  };
  _showPremiumSheet(
    context,
    child: _SheetColumn(
      hero: Image.asset(
        _exploreAssets[title]!,
        height: 150,
        fit: BoxFit.contain,
      ),
      chip: chip,
      title: title,
      body: body,
      extra: _SheetProgress(value: progress, label: progressLabel),
    ),
  );
}

void _showMilestone(
  BuildContext context,
  Achievement achievement,
  AchievementStatus status,
  int currentKm,
) {
  final target = achievement.targetKm ?? currentKm;
  final progress = (currentKm / target).clamp(0.0, 1.0);
  final statusLabel = switch (status) {
    AchievementStatus.earned => 'EARNED',
    AchievementStatus.inProgress => 'IN PROGRESS',
    AchievementStatus.locked => 'LOCKED',
  };
  _showPremiumSheet(
    context,
    child: _SheetColumn(
      hero: _AchievementBadge(id: achievement.id, status: status, size: 174),
      chip: statusLabel,
      title: achievement.name,
      body: achievement.description,
      extra: Column(
        children: [
          _SheetProgress(
            value: progress,
            label: '${math.min(currentKm, target)} / $target KM',
          ),
          if (achievement.rewardLabel != null) ...[
            const SizedBox(height: 13),
            _RewardLine(label: achievement.rewardLabel!),
          ],
        ],
      ),
    ),
  );
}

void _showStage(BuildContext context, DemoState state) {
  if (!state.areGamesAvailable) {
    _showPremiumSheet(
      context,
      child: _SheetColumn(
        hero: ClipRRect(
          borderRadius: AppRadii.card,
          child: SizedBox(
            height: 150,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.flip(
                  flipX: true,
                  child: Image.asset(
                    'assets/images/home/jelajah_promo_train.png',
                    fit: BoxFit.cover,
                  ),
                ),
                const ColoredBox(color: Color(0x5524116D)),
                const Center(
                  child: Icon(
                    Icons.lock_rounded,
                    color: AppColors.white,
                    size: 48,
                  ),
                ),
              ],
            ),
          ),
        ),
        chip: 'JOURNEY REQUIRED',
        title: 'Start a journey to play',
        body:
            'Rail Adventure and Rail Rush are available while an active journey is in progress.',
        extra: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.liveJourneyPath);
            },
            icon: const Icon(Icons.train_rounded),
            label: const Text('Open Live Journey'),
          ),
        ),
      ),
    );
    return;
  }
  _showPremiumSheet(
    context,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Yogyakarta Stage',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 5),
        Text(
          state.puzzleJalurCompleted
              ? 'Rail Rush complete · +${state.jelajahGamePoints} Poin Jelajah. Choose a challenge to replay.'
              : state.isJourneyComplete
              ? 'Journey complete. Both local challenges remain available to replay.'
              : 'Play during your active journey. Rail Rush progress is saved on this device.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF687792)),
        ),
        const SizedBox(height: 18),
        _GameCard(
          title: 'Rail Adventure',
          subtitle: state.trainRunnerCompleted
              ? 'Best ${state.trainRunnerBestScore} · ${state.trainRunnerBestTickets} tickets'
              : 'Jump, collect tickets, and use boost',
          image:
              'assets/images/games/train_runner/yogyakarta_night_panorama.png',
          color: const Color(0xFF245FD8),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.trainRunnerPath);
          },
        ),
        const SizedBox(height: 12),
        _GameCard(
          title: 'Rail Rush',
          subtitle: state.puzzleJalurCompleted
              ? '5/5 checkpoints · Rail Pathfinder · +50 Poin Jelajah'
              : '${state.railRushStationStampIds.length}/5 checkpoints · rotate tracks before time runs out',
          image:
              'assets/images/games/puzzle_jalur/yogyakarta_station_strip.png',
          color: const Color(0xFF6337CF),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.puzzleJalurPath);
          },
        ),
      ],
    ),
  );
}

class _SheetColumn extends StatelessWidget {
  const _SheetColumn({
    required this.hero,
    required this.chip,
    required this.title,
    required this.body,
    this.extra,
  });

  final Widget hero;
  final String chip;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(child: hero),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: const BoxDecoration(
            color: AppColors.softBlue,
            borderRadius: AppRadii.chip,
          ),
          child: Text(
            chip,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.kaiBlue,
              letterSpacing: .8,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 7),
        Text(
          body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF687792),
            height: 1.35,
          ),
        ),
        if (extra != null) ...[const SizedBox(height: 18), extra!],
      ],
    );
  }
}

class _SheetProgress extends StatelessWidget {
  const _SheetProgress({required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Progress',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.navy),
            ),
            const Spacer(),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.kaiBlue),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: AppRadii.chip,
          child: LinearProgressIndicator(
            value: value,
            minHeight: 9,
            backgroundColor: const Color(0xFFE8EDFA),
            valueColor: const AlwaysStoppedAnimation(AppColors.kaiBlue),
          ),
        ),
      ],
    );
  }
}

class _RewardLine extends StatelessWidget {
  const _RewardLine({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.goldSurface,
        borderRadius: AppRadii.compactCard,
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard_rounded, color: Color(0xFF9B6500)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Reward: $label',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: const Color(0xFF805900)),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: AppRadii.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: SizedBox(
          height: 132,
          child: ClipRRect(
            borderRadius: AppRadii.card,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  image,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xEE101B4B), Color(0x4424116D)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: AppColors.white),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              maxLines: 2,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: const Color(0xFFE1E7FF)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Color(0x33FFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
