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
import '../../../data/models/daily_engagement.dart';
import '../../../data/models/engagement.dart';
import '../../../data/models/loyalty_wallet.dart';
import '../../train_runner/domain/rail_adventure_catalog.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/section_title_row.dart';

const _badgeAssets = <String, String>{
  'first-tracks': 'assets/images/jelajah/badges/first_tracks.webp',
  'java-pathfinder': 'assets/images/jelajah/badges/java_pathfinder.webp',
  'island-voyager': 'assets/images/jelajah/badges/island_voyager.webp',
  'nusantara-master': 'assets/images/jelajah/badges/nusantara_master.webp',
};

const _exploreAssets = <String, String>{
  'West Java Explorer': 'assets/images/jelajah/explore/west_java.webp',
  'Mudik Journey': 'assets/images/jelajah/explore/mudik_journey.webp',
  'Hidden': 'assets/images/jelajah/explore/hidden.webp',
};

class JelajahScreen extends ConsumerWidget {
  const JelajahScreen({this.section = JelajahSection.today, super.key});

  final JelajahSection section;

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
              88,
            ),
            sliver: SliverList.list(
              children: [
                _JelajahSectionTabs(
                  selected: section,
                  onSelected: (value) => context.go(switch (value) {
                    JelajahSection.today => AppRoutes.jelajahTodayLocation,
                    JelajahSection.explore => AppRoutes.jelajahExploreLocation,
                    JelajahSection.collection =>
                      AppRoutes.jelajahCollectionLocation,
                  }),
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
                  child: switch (section) {
                    JelajahSection.today => _TodayContent(
                      key: const ValueKey('today'),
                      state: state,
                    ),
                    JelajahSection.explore => _ExploreContent(
                      key: const ValueKey('explore'),
                      state: state,
                      onCategorySelected: controller.selectJelajahCategory,
                    ),
                    JelajahSection.collection => _CollectionContent(
                      key: const ValueKey('collection'),
                      state: state,
                    ),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JelajahSectionTabs extends StatelessWidget {
  const _JelajahSectionTabs({required this.selected, required this.onSelected});

  final JelajahSection selected;
  final ValueChanged<JelajahSection> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = {
      JelajahSection.today: 'Hari Ini',
      JelajahSection.explore: 'Eksplorasi',
      JelajahSection.collection: 'Koleksi',
    };
    return Container(
      key: const Key('jelajah-section-tabs'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F8),
        borderRadius: AppRadii.chip,
        border: Border.all(color: const Color(0xFFE3E8F2)),
      ),
      child: Row(
        children: JelajahSection.values.map((section) {
          final active = selected == section;
          return Expanded(
            child: Semantics(
              selected: active,
              button: true,
              child: InkWell(
                key: Key('jelajah-section-${section.name}'),
                onTap: () => onSelected(section),
                borderRadius: AppRadii.chip,
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.kaiBlue : Colors.transparent,
                    borderRadius: AppRadii.chip,
                    boxShadow: active
                        ? const [
                            BoxShadow(
                              color: Color(0x26345DE8),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    labels[section]!,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: active ? AppColors.white : const Color(0xFF66738C),
                      fontWeight: FontWeight.w800,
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

class _ExploreContent extends StatelessWidget {
  const _ExploreContent({
    super.key,
    required this.state,
    required this.onCategorySelected,
  });

  final DemoState state;
  final ValueChanged<JelajahCategory> onCategorySelected;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _CategoryTabs(
        selected: state.jelajahCategory,
        onSelected: onCategorySelected,
      ),
      const SizedBox(height: 16),
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        child: state.jelajahCategory == JelajahCategory.distance
            ? _DistanceContent(key: const ValueKey('distance'), state: state)
            : _CategoryContent(
                key: ValueKey(state.jelajahCategory),
                category: state.jelajahCategory,
              ),
      ),
    ],
  );
}

class _TodayContent extends ConsumerStatefulWidget {
  const _TodayContent({super.key, required this.state});

  final DemoState state;

  @override
  ConsumerState<_TodayContent> createState() => _TodayContentState();
}

class _TodayContentState extends ConsumerState<_TodayContent> {
  var _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(demoControllerProvider.notifier)
          .initializeDailyEngagement(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final daily = state.dailyEngagement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DailyPassportCard(
          daily: daily,
          points: state.railPoints,
          onClaim: _claimCheckIn,
        ),
        const SizedBox(height: 22),
        SectionTitleRow(
          title: 'Misi hari ini',
          trailingLabel: daily.allMissionsComplete ? 'Hari lengkap' : null,
        ),
        const SizedBox(height: 10),
        _DailyMissionPanel(state: state, onOpen: _openMission),
        const SizedBox(height: 22),
        const SectionTitleRow(title: 'Lanjutkan perjalanan'),
        const SizedBox(height: 10),
        _TodayJourneyCard(state: state),
      ],
    );
  }

  void _claimCheckIn() {
    final result = ref
        .read(demoControllerProvider.notifier)
        .claimDailyCheckIn(DateTime.now());
    final message = result.alreadyCheckedIn
        ? 'Stempel hari ini sudah diklaim.'
        : result.rewardPoints > 0
        ? 'Check-in berhasil · +${result.rewardPoints} Poin Rail'
        : 'Check-in berhasil. Sampai jumpa besok!';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openMission(DailyMissionAction action) {
    final controller = ref.read(demoControllerProvider.notifier);
    switch (action) {
      case DailyMissionAction.openTicket:
        context.push(AppRoutes.ticketsPath);
      case DailyMissionAction.askLoko:
        controller.recordLokoOpened(AssistantEntryContext.jelajah);
        context.push(
          AppRoutes.assistantLocation(AssistantEntryContext.jelajah.name),
        );
      case DailyMissionAction.openStationGuide:
        context.push(AppRoutes.liveJourneyPath);
      case DailyMissionAction.viewRewards:
        controller.recordRewardViewed();
        context.push(AppRoutes.rewardsPath);
      case DailyMissionAction.saveNextJourney:
        controller.saveNextJourneyIdea(bandungJourneyIdea.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Inspirasi Bandung sudah disimpan.')),
          );
      case DailyMissionAction.playGame:
        context.go(AppRoutes.jelajahExploreLocation);
    }
  }
}

class _DailyPassportCard extends StatelessWidget {
  const _DailyPassportCard({
    required this.daily,
    required this.points,
    required this.onClaim,
  });

  final DailyEngagementProgress daily;
  final int points;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final checkedToday = daily.isCheckedInOn(DateTime.now());
    final currentDay = daily.cycleDay == 0 ? 1 : daily.cycleDay;
    return Container(
      key: const Key('daily-passport-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3021A5), Color(0xFF6847DD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x303E2BB8),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0x1FFFFFFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFFFD76B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paspor Harian',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      daily.streak == 0
                          ? 'Mulai rangkaian perjalananmu'
                          : '${daily.streak} hari berturut-turut',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFDCD7FF),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x1FFFFFFF),
                  borderRadius: AppRadii.chip,
                ),
                child: Text(
                  '$points poin',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final day = index + 1;
              final stamped = daily.streak > 0 && day <= daily.cycleDay;
              final reward = day == 3
                  ? '+10'
                  : day == 7
                  ? '+25'
                  : null;
              return _PassportStamp(
                day: day,
                stamped: stamped,
                current: day == currentDay,
                reward: reward,
              );
            }),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              key: const Key('daily-check-in-button'),
              onPressed: checkedToday ? null : onClaim,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0x24FFFFFF),
                disabledForegroundColor: const Color(0xFFDDD9F7),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF3927AD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                checkedToday
                    ? Icons.check_circle_rounded
                    : Icons.fingerprint_rounded,
              ),
              label: Text(
                checkedToday
                    ? 'Sudah check-in hari ini'
                    : 'Ambil stempel hari ini',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PassportStamp extends StatelessWidget {
  const _PassportStamp({
    required this.day,
    required this.stamped,
    required this.current,
    this.reward,
  });

  final int day;
  final bool stamped;
  final bool current;
  final String? reward;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: stamped
              ? const Color(0xFFFFD263)
              : current
              ? const Color(0x30FFFFFF)
              : const Color(0x18FFFFFF),
          shape: BoxShape.circle,
          border: Border.all(
            color: current ? Colors.white : const Color(0x33FFFFFF),
            width: current ? 2 : 1,
          ),
        ),
        child: Icon(
          stamped ? Icons.train_rounded : Icons.circle_outlined,
          size: stamped ? 20 : 13,
          color: stamped ? const Color(0xFF4A2E91) : const Color(0xFFCAC3F4),
        ),
      ),
      const SizedBox(height: 5),
      Text(
        reward ?? 'H$day',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: reward == null
              ? const Color(0xFFD8D2F7)
              : const Color(0xFFFFD970),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _DailyMissionPanel extends StatelessWidget {
  const _DailyMissionPanel({required this.state, required this.onOpen});

  final DemoState state;
  final ValueChanged<DailyMissionAction> onOpen;

  @override
  Widget build(BuildContext context) {
    final daily = state.dailyEngagement;
    final missions = daily.assignedMissionActions;
    if (missions.isEmpty) {
      return const _DailyMissionSkeleton();
    }
    return Container(
      key: const Key('daily-mission-panel'),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0E5F0)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < missions.length; index++) ...[
            _MissionRow(
              action: missions[index],
              completed: daily.completedMissionActions.contains(
                missions[index],
              ),
              onTap: () => onOpen(missions[index]),
            ),
            if (index != missions.length - 1)
              const Divider(height: 1, indent: 62, color: Color(0xFFE1E6F0)),
          ],
        ],
      ),
    );
  }
}

class _DailyMissionSkeleton extends StatefulWidget {
  const _DailyMissionSkeleton();

  @override
  State<_DailyMissionSkeleton> createState() => _DailyMissionSkeletonState();
}

class _DailyMissionSkeletonState extends State<_DailyMissionSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _controller
        ..stop()
        ..value = .35;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('daily-mission-skeleton'),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0E5F0)),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final position = _reducedMotion ? .35 : _controller.value;
          return Column(
            children: [
              for (var index = 0; index < 3; index++) ...[
                _MissionSkeletonRow(position: position),
                if (index != 2)
                  const Divider(
                    height: 1,
                    indent: 62,
                    color: Color(0xFFE1E6F0),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MissionSkeletonRow extends StatelessWidget {
  const _MissionSkeletonRow({required this.position});

  final double position;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            _ShimmerBlock(
              position: position,
              width: 34,
              height: 34,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBlock(
                    position: position,
                    width: 154,
                    height: 11,
                    radius: 6,
                  ),
                  const SizedBox(height: 7),
                  _ShimmerBlock(
                    position: position,
                    width: 98,
                    height: 8,
                    radius: 5,
                  ),
                ],
              ),
            ),
            _ShimmerBlock(
              position: position,
              width: 44,
              height: 20,
              radius: 10,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({
    required this.position,
    required this.width,
    required this.height,
    required this.radius,
  });

  final double position;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final center = -1.4 + position * 2.8;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(center - 1, 0),
          end: Alignment(center + 1, 0),
          colors: const [
            Color(0xFFE4E8F1),
            Color(0xFFF5F7FC),
            Color(0xFFE4E8F1),
          ],
          stops: const [.2, .5, .8],
        ),
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({
    required this.action,
    required this.completed,
    required this.onTap,
  });

  final DailyMissionAction action;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, icon) = switch (action) {
      DailyMissionAction.openTicket => (
        'Buka Tiket Saya',
        'Lihat detail perjalanan hari ini',
        Icons.confirmation_number_outlined,
      ),
      DailyMissionAction.askLoko => (
        'Tanya Loko',
        'Dapatkan bantuan sesuai perjalananmu',
        Icons.chat_bubble_outline_rounded,
      ),
      DailyMissionAction.openStationGuide => (
        'Buka Station Guide',
        'Kenali stasiun pemberhentian berikutnya',
        Icons.map_outlined,
      ),
      DailyMissionAction.viewRewards => (
        'Lihat Rewards Wallet',
        'Periksa benefit yang sudah terbuka',
        Icons.wallet_giftcard_outlined,
      ),
      DailyMissionAction.saveNextJourney => (
        'Simpan inspirasi Bandung',
        'Siapkan cerita perjalanan berikutnya',
        Icons.bookmark_add_outlined,
      ),
      DailyMissionAction.playGame => (
        'Mainkan satu game',
        'Rail Adventure atau Rail Rush',
        Icons.sports_esports_outlined,
      ),
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('daily-mission-${action.name}'),
        onTap: completed ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: completed
                        ? const Color(0xFFE4F6EC)
                        : const Color(0xFFE9EEFF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    completed ? Icons.check_rounded : icon,
                    size: 20,
                    color: completed ? AppColors.success : AppColors.kaiBlue,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        completed ? 'Selesai' : subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: completed
                              ? AppColors.success
                              : const Color(0xFF6F7D98),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!completed)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF8793AA),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayJourneyCard extends StatelessWidget {
  const _TodayJourneyCard({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F4FC),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.kaiBlue,
            shape: BoxShape.circle,
          ),
          child: Icon(
            state.isJourneyComplete
                ? Icons.emoji_events_rounded
                : Icons.train_rounded,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.isJourneyComplete
                    ? 'Cerita Yogyakarta selesai'
                    : 'Menuju Yogyakarta',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                state.isJourneyComplete
                    ? '${state.distanceKm} KM terkumpul · lihat koleksi baru'
                    : 'Taksaka 84 · perjalanan aktif',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF697792)),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: state.isJourneyComplete ? 'Buka koleksi' : 'Buka perjalanan',
          onPressed: () => context.go(
            state.isJourneyComplete
                ? AppRoutes.jelajahCollectionLocation
                : AppRoutes.liveJourneyPath,
          ),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ],
    ),
  );
}

class _CollectionContent extends ConsumerWidget {
  const _CollectionContent({super.key, required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = state.loyaltyWallet
        .rewardsWithStatus(RewardStatus.available)
        .length;
    final used = state.loyaltyWallet
        .rewardsWithStatus(RewardStatus.redeemed)
        .length;
    final earnedBadges = state.isJourneyComplete ? 2 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('collection-summary-card'),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF182D74), Color(0xFF4F39C6)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Koleksi Rina',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _CollectionMetric(
                    label: 'Poin Rail',
                    value: '${state.railPoints}',
                  ),
                  _CollectionMetric(
                    label: 'KM Jelajah',
                    value: '${state.distanceKm}',
                  ),
                  _CollectionMetric(label: 'Badge', value: '$earnedBadges/4'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionTitleRow(
          title: 'Badge perjalanan',
          trailingLabel: '$earnedBadges dari 4',
        ),
        const SizedBox(height: 10),
        _CollectionBadgeRail(state: state),
        const SizedBox(height: 22),
        const SectionTitleRow(title: 'Reward & benefit'),
        const SizedBox(height: 10),
        _CollectionListCard(
          icon: Icons.wallet_giftcard_rounded,
          title: '$available reward tersedia',
          subtitle: '$used sudah digunakan · ${state.railPoints} Poin Rail',
          actionLabel: 'Buka wallet',
          onTap: () {
            ref.read(demoControllerProvider.notifier).recordRewardViewed();
            context.push(AppRoutes.rewardsPath);
          },
        ),
        const SizedBox(height: 10),
        _CollectionListCard(
          icon: Icons.approval_rounded,
          title: '${state.railRushStationStampIds.length}/5 stempel Rail Rush',
          subtitle: state.railRushBadgeUnlocked
              ? 'Rail Pathfinder sudah terbuka'
              : 'Selesaikan campaign untuk membuka badge',
          actionLabel: 'Lihat game',
          onTap: () => context.push(AppRoutes.puzzleJalurPath),
        ),
      ],
    );
  }
}

class _CollectionMetric extends StatelessWidget {
  const _CollectionMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: const Color(0xFFD5DDF8)),
        ),
      ],
    ),
  );
}

class _CollectionBadgeRail extends StatelessWidget {
  const _CollectionBadgeRail({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final badges = <(String, String, bool)>[
      ('First Tracks', _badgeAssets['first-tracks']!, true),
      (
        'Java Pathfinder',
        _badgeAssets['java-pathfinder']!,
        state.isJourneyComplete,
      ),
      ('Island Voyager', _badgeAssets['island-voyager']!, false),
      ('Nusantara Master', _badgeAssets['nusantara-master']!, false),
    ];
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: badges.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final badge = badges[index];
          return Container(
            width: 112,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE1E6F0)),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Opacity(
                    opacity: badge.$3 ? 1 : .38,
                    child: Image.asset(badge.$2, fit: BoxFit.contain),
                  ),
                ),
                Text(
                  badge.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CollectionListCard extends StatelessWidget {
  const _CollectionListCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF7F8FC),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFE8EDFF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.kaiBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF6C7891),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              actionLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.kaiBlue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DistanceContent extends ConsumerWidget {
  const _DistanceContent({super.key, required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(demoControllerProvider.notifier);
    return Column(
      children: [
        _SoftReveal(delay: 0, child: _ExplorerHero(state: state)),
        if (state.isJourneyComplete) ...[
          const SizedBox(height: AppSpacing.md),
          _SoftReveal(
            delay: 40,
            child: _JelajahPostJourneyCard(
              inspirationSaved: state.isJourneyIdeaSaved(bandungJourneyIdea.id),
              onRewards: () => context.push(AppRoutes.rewardsPath),
              onSave: () =>
                  controller.saveNextJourneyIdea(bandungJourneyIdea.id),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _SoftReveal(
          delay: 60,
          child: _GameJourneyHub(
            state: state,
            onRailAdventure: () => context.push(AppRoutes.trainRunnerPath),
            onRailRush: () => context.push(AppRoutes.puzzleJalurPath),
            onActivateJourney: () => context.push(AppRoutes.liveJourneyPath),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionTitleRow(
          title: 'Explore More',
          trailingLabel: 'See all',
          onTrailingTap: () => _showExploreOverview(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SoftReveal(
          delay: 100,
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
        _SoftReveal(delay: 140, child: _MilestonePanel(state: state)),
      ],
    );
  }
}

class _JelajahPostJourneyCard extends StatelessWidget {
  const _JelajahPostJourneyCard({
    required this.inspirationSaved,
    required this.onRewards,
    required this.onSave,
  });

  final bool inspirationSaved;
  final VoidCallback onRewards;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('jelajah-post-journey-card'),
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFEEF3FF), Color(0xFFF8F3FF)],
      ),
      borderRadius: AppRadii.card,
      border: Border.all(color: const Color(0xFFDDE3F7)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Cerita Yogyakarta selesai',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Chip(label: Text('942 KM')),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Achievement dan voucher sudah tersedia. Berikutnya: ${bandungJourneyIdea.title.toLowerCase()}.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF65728E)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onRewards,
                child: const Text('Buka wallet'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                key: const Key('jelajah-save-bandung'),
                onPressed: inspirationSaved ? null : onSave,
                icon: Icon(
                  inspirationSaved
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  size: 18,
                ),
                label: Text(inspirationSaved ? 'Tersimpan' : 'Simpan Bandung'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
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
            'assets/images/home/home_header_scene.webp',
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
                    tooltip: 'Tentang Jelajah Nusantara',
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
    const icons = {
      JelajahCategory.distance: Icons.route_rounded,
      JelajahCategory.cities: Icons.location_city_rounded,
      JelajahCategory.events: Icons.event_rounded,
      JelajahCategory.hidden: Icons.lock_open_rounded,
    };
    return SingleChildScrollView(
      key: const Key('explore-category-nav'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: JelajahCategory.values.map((category) {
          final active = category == selected;
          final label = switch (category) {
            JelajahCategory.distance => 'Distance',
            JelajahCategory.cities => 'Cities',
            JelajahCategory.events => 'Events',
            JelajahCategory.hidden => 'Hidden',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: Key('explore-category-${category.name}'),
              selected: active,
              onSelected: (_) => onSelected(category),
              showCheckmark: false,
              avatar: Icon(
                icons[category],
                size: 17,
                color: active ? AppColors.white : const Color(0xFF74819E),
              ),
              label: Text(label),
              labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: active ? AppColors.white : const Color(0xFF596884),
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
              backgroundColor: const Color(0xFFF3F5FA),
              selectedColor: AppColors.kaiBlue,
              side: BorderSide(
                color: active ? AppColors.kaiBlue : const Color(0xFFE1E6F0),
              ),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
      label: '${(progress * 100).round()} persen menuju milestone berikutnya',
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

class _GameJourneyHub extends StatelessWidget {
  const _GameJourneyHub({
    required this.state,
    required this.onRailAdventure,
    required this.onRailRush,
    required this.onActivateJourney,
  });

  final DemoState state;
  final VoidCallback onRailAdventure;
  final VoidCallback onRailRush;
  final VoidCallback onActivateJourney;

  @override
  Widget build(BuildContext context) {
    final score = state.trainRunnerBestScore;
    final theme = railAdventureThemeForScore(score);
    final skin = railAdventureSkinById(state.selectedRailAdventureSkinId);
    final stars = state.railRushBestStars.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    final nextLevel = state.railRushHighestUnlockedLevel.clamp(1, 5);
    const cities = ['Jakarta', 'Cirebon', 'Tegal', 'Purwokerto', 'Yogyakarta'];
    final adventureTarget = switch (theme) {
      RailAdventureTheme.jakarta => '${4000 - score} lagi menuju Cirebon',
      RailAdventureTheme.cirebon => '${8000 - score} lagi menuju Yogyakarta',
      RailAdventureTheme.yogyakarta => 'Yogyakarta terbuka · kejar rekor baru',
    };

    return Column(
      key: const Key('game-journey-hub'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Game Perjalanan',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.areGamesAvailable
                        ? 'Main sambil perjalanan, lanjutkan progres kapan saja'
                        : 'Aktifkan perjalanan untuk membuka dua tantangan',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF71809C),
                    ),
                  ),
                ],
              ),
            ),
            _HubStatus(
              label: state.areGamesAvailable ? 'TERBUKA' : 'TERKUNCI',
              active: state.areGamesAvailable,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _AdventureHubCard(
          enabled: state.areGamesAvailable,
          backgroundAsset: 'assets/images/${theme.farAsset}',
          skinAsset: skin.assetPath,
          city: theme.city,
          bestScore: score,
          coins: state.railAdventureCoins,
          target: adventureTarget,
          onTap: onRailAdventure,
        ),
        const SizedBox(height: 10),
        _RailRushHubCard(
          enabled: state.areGamesAvailable,
          stars: stars,
          completed: state.railRushStationStampIds.length,
          nextLevel: nextLevel,
          nextCity: cities[nextLevel - 1],
          dailyStreak: state.railRushDailyStreak,
          badgeUnlocked: state.railRushBadgeUnlocked,
          onTap: onRailRush,
        ),
        if (!state.areGamesAvailable) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('game-hub-activate-journey'),
              onPressed: onActivateJourney,
              icon: const Icon(Icons.train_rounded),
              label: const Text('Aktifkan perjalanan'),
            ),
          ),
        ],
      ],
    );
  }
}

class _HubStatus extends StatelessWidget {
  const _HubStatus({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: active ? const Color(0xFFE6F7EF) : const Color(0xFFF0F2F7),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: active ? const Color(0xFF178154) : const Color(0xFF78849A),
        fontWeight: FontWeight.w800,
        letterSpacing: .5,
      ),
    ),
  );
}

class _AdventureHubCard extends StatelessWidget {
  const _AdventureHubCard({
    required this.enabled,
    required this.backgroundAsset,
    required this.skinAsset,
    required this.city,
    required this.bestScore,
    required this.coins,
    required this.target,
    required this.onTap,
  });

  final bool enabled;
  final String backgroundAsset;
  final String skinAsset;
  final String city;
  final int bestScore;
  final int coins;
  final String target;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    key: const Key('game-hub-rail-adventure'),
    color: const Color(0xFF102C51),
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        height: 194,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              backgroundAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              excludeFromSemantics: true,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xF013294A),
                    Color(0x8C143861),
                    Color(0x22143861),
                  ],
                  stops: [0, .58, 1],
                ),
              ),
            ),
            Positioned(
              right: -14,
              bottom: -5,
              width: 150,
              height: 135,
              child: Opacity(
                opacity: enabled ? 1 : .4,
                child: Image.asset(skinAsset, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 16, 128, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Rail Adventure',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x2FFFFFFF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          city,
                          style: const TextStyle(
                            color: Color(0xFFCFE6FF),
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Lintasi kota,\nkumpulkan coin',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    target,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFBBD6F4),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      _HubMetric(
                        icon: Icons.emoji_events_outlined,
                        value: '$bestScore',
                      ),
                      const SizedBox(width: 8),
                      _HubMetric(
                        icon: Icons.monetization_on_rounded,
                        value: '$coins coin',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!enabled) const _HubLockedOverlay(),
          ],
        ),
      ),
    ),
  );
}

class _RailRushHubCard extends StatelessWidget {
  const _RailRushHubCard({
    required this.enabled,
    required this.stars,
    required this.completed,
    required this.nextLevel,
    required this.nextCity,
    required this.dailyStreak,
    required this.badgeUnlocked,
    required this.onTap,
  });

  final bool enabled;
  final int stars;
  final int completed;
  final int nextLevel;
  final String nextCity;
  final int dailyStreak;
  final bool badgeUnlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    key: const Key('game-hub-rail-rush'),
    color: const Color(0xFF201064),
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        height: 194,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/jelajah/rail_rush_hub_bg.webp',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              excludeFromSemantics: true,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFA1B0B59),
                    Color(0xD9210C68),
                    Color(0x4D2B147D),
                    Color(0x102B147D),
                  ],
                  stops: [0, .42, .72, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 15, 110, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0x802A146F),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x45FFFFFF)),
                        ),
                        child: const Icon(
                          Icons.route_rounded,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rail Rush',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              badgeUnlocked
                                  ? 'Rail Pathfinder terbuka'
                                  : 'Level $nextLevel · $nextCity berikutnya',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: const Color(0xFFD8CCFF)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  _CheckpointRail(completed: completed, onDark: true),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _HubMetric(
                          icon: Icons.star_rounded,
                          value: '$stars/15 stars',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HubMetric(
                          icon: Icons.local_fire_department_rounded,
                          value: 'Daily $dailyStreak hari',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!enabled) const _HubLockedOverlay(),
          ],
        ),
      ),
    ),
  );
}

class _CheckpointRail extends StatelessWidget {
  const _CheckpointRail({required this.completed, this.onDark = false});

  final int completed;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(9, (index) {
      if (index.isOdd) {
        final reached = completed > index ~/ 2;
        return Expanded(
          child: Container(
            height: 2,
            color: reached
                ? (onDark ? const Color(0xFF77ADFF) : AppColors.kaiBlue)
                : (onDark ? const Color(0x4DFFFFFF) : const Color(0xFFD6D8E8)),
          ),
        );
      }
      final checkpoint = index ~/ 2 + 1;
      final reached = checkpoint <= completed;
      final current = checkpoint == (completed + 1).clamp(1, 5);
      return Container(
        width: current ? 24 : 18,
        height: current ? 24 : 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: reached
              ? (onDark ? const Color(0xFF4B78EF) : AppColors.kaiBlue)
              : current
              ? AppColors.white
              : (onDark ? const Color(0x4DFFFFFF) : const Color(0xFFE1E3EF)),
          border: current
              ? Border.all(
                  color: onDark ? const Color(0xFF93B9FF) : AppColors.kaiBlue,
                  width: 2,
                )
              : null,
        ),
        child: Text(
          '$checkpoint',
          style: TextStyle(
            color: reached
                ? AppColors.white
                : (onDark ? const Color(0xFF251360) : AppColors.navy),
            fontSize: 8,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }),
  );
}

class _HubMetric extends StatelessWidget {
  const _HubMetric({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0x2AFFFFFF),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFFFFD266)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HubLockedOverlay extends StatelessWidget {
  const _HubLockedOverlay();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xA6F4F6FA),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_rounded, size: 16, color: AppColors.navy),
            SizedBox(width: 6),
            Text(
              'Perjalanan diperlukan',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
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

class _EventsContent extends ConsumerWidget {
  const _EventsContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoControllerProvider);
    final progress = state.mudikJourneyProgress;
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
          footer: state.mudikJourneyStarted
              ? '$progress/3 objective selesai · 12 days remaining'
              : 'Belum dimulai · 12 days remaining',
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
          'assets/images/home/home_header_scene.webp',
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
  if (title == 'Mudik Journey') {
    _showMudikJourney(context);
    return;
  }
  final (chip, body, progress, progressLabel) = switch (title) {
    'West Java Explorer' => (
      'CITY COLLECTION',
      'Discover four connected cities across West Java. Jakarta, Bandung, and Cirebon are already part of your railway atlas.',
      .75,
      '3 of 4 cities',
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

void _showMudikJourney(BuildContext context) {
  _showPremiumSheet(
    context,
    child: Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(demoControllerProvider);
        final controller = ref.read(demoControllerProvider.notifier);
        final progress = state.mudikJourneyProgress;
        return _SheetColumn(
          hero: SizedBox(
            width: double.infinity,
            height: 140,
            child: Image.asset(
              _exploreAssets['Mudik Journey']!,
              fit: BoxFit.contain,
            ),
          ),
          chip: state.mudikJourneyStarted
              ? 'CHALLENGE AKTIF'
              : 'LIMITED EDITION',
          title: 'Mudik Journey',
          body:
              'Selesaikan tiga objective lintas perjalanan dan game. Countdown serta reward bersifat demo lokal.',
          extra: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SheetProgress(
                value: progress / 3,
                label: '$progress / 3 objective selesai',
              ),
              const SizedBox(height: 12),
              _ChallengeObjective(
                label: 'Selesaikan satu perjalanan',
                complete: state.isJourneyComplete,
              ),
              _ChallengeObjective(
                label: 'Mainkan Rail Adventure',
                complete: state.trainRunnerCompleted,
              ),
              _ChallengeObjective(
                label: 'Selesaikan campaign Rail Rush',
                complete: state.puzzleJalurCompleted,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('start-mudik-journey'),
                  onPressed: state.mudikJourneyStarted
                      ? null
                      : controller.startMudikJourney,
                  icon: Icon(
                    state.mudikJourneyStarted
                        ? Icons.check_circle_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    state.mudikJourneyStarted
                        ? 'Challenge sedang berjalan'
                        : 'Mulai challenge',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Progress hanya untuk sesi demo dan tidak terkait event KAI aktual.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _ChallengeObjective extends StatelessWidget {
  const _ChallengeObjective({required this.label, required this.complete});

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      children: [
        Icon(
          complete ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          color: complete ? AppColors.success : const Color(0xFF97A1B5),
          size: 20,
        ),
        const SizedBox(width: 9),
        Expanded(child: Text(label)),
      ],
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
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: AppColors.kaiBlue),
                ),
              ),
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
