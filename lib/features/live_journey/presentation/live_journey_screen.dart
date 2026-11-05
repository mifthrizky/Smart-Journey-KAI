import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/engagement.dart';
import '../../../data/models/journey.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/compact_journey_header.dart';
import '../../../shared/widgets/primary_gradient_button.dart';
import '../../../shared/widgets/status_pill.dart';

class LiveJourneyScreen extends ConsumerWidget {
  const LiveJourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoControllerProvider);
    final journey = state.journey;

    return ColoredBox(
      color: const Color(0xFFF8FAFF),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _LiveHeader(journey: journey),
            Container(
              color: const Color(0xFFF8FAFF),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                88,
              ),
              child: Column(
                children: [
                  _RouteOverviewCard(journey: journey),
                  const SizedBox(height: AppSpacing.md),
                  _JourneyProgressCard(journey: journey),
                  const SizedBox(height: AppSpacing.md),
                  _StationTimeline(stations: journey.stations),
                  const SizedBox(height: AppSpacing.md),
                  _UnlockTeaser(
                    currentDistance: state.distanceKm,
                    rewardDistance: journey.distanceRewardKm,
                    complete: state.isJourneyComplete,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _JourneyAssistantCard(
                    minutes: journey.minutesToNextStop,
                    station: journey.nextStop,
                    reminderEnabled: state.arrivalReminderEnabled,
                    onGuide: () {
                      ref
                          .read(demoControllerProvider.notifier)
                          .recordStationGuideOpened();
                      _showStationGuide(context, journey);
                    },
                    onReminder: () {
                      ref
                          .read(demoControllerProvider.notifier)
                          .toggleArrivalReminder();
                      final enabled = !state.arrivalReminderEnabled;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              enabled
                                  ? 'Pengingat kedatangan Purwokerto diaktifkan.'
                                  : 'Pengingat kedatangan dinonaktifkan.',
                            ),
                          ),
                        );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _DemoArrivalControl(
                    completed: state.isJourneyComplete,
                    onPressed: () {
                      if (!state.isJourneyComplete) {
                        ref
                            .read(demoControllerProvider.notifier)
                            .completeJourney();
                      }
                      context.push(AppRoutes.achievementPath);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveHeader extends StatelessWidget {
  const _LiveHeader({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.homePath);
      }
    }

    return CompactJourneyHeader(
      headerKey: const Key('live-journey-header'),
      backButtonKey: const Key('live-journey-back-button'),
      titleKey: const Key('live-journey-header-title'),
      subtitleKey: const Key('live-journey-header-subtitle'),
      title: 'Live Journey',
      subtitle: '${journey.serviceLabel} · ${journey.routeLabel}',
      onBack: goBack,
      trailing: IconButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data perjalanan merupakan simulasi demo.'),
            ),
          );
        },
        tooltip: 'Opsi perjalanan',
        icon: const Icon(Icons.more_horiz, color: AppColors.white),
      ),
    );
  }
}

class _RouteOverviewCard extends StatelessWidget {
  const _RouteOverviewCard({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.softCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                const Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatusPill(
                      label: 'Tepat waktu',
                      icon: Icons.check_circle,
                      tone: StatusPillTone.success,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      MediaQuery.sizeOf(context).width < 390
                          ? 'Just now'
                          : 'Updated just now',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF8291B3),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 190, child: _RouteMap()),
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                _Metric(
                  icon: Icons.speed_rounded,
                  value: '${journey.speedKmh} km/h',
                  label: 'Kecepatan',
                ),
                const _MetricDivider(),
                _Metric(
                  icon: Icons.location_on_outlined,
                  value: '${journey.traveledKm} KM',
                  label: 'Ditempuh',
                ),
                const _MetricDivider(),
                _Metric(
                  icon: Icons.flag_outlined,
                  value: '${journey.remainingKm} KM',
                  label: 'Tersisa',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteMap extends StatefulWidget {
  const _RouteMap();

  @override
  State<_RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<_RouteMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/live_journey/java_map_base.webp',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _JavaRoutePainter(_motion)),
            ),
            _MapLabel(
              left: constraints.maxWidth * .07,
              top: 34,
              city: 'Jakarta',
              station: 'Gambir',
              active: true,
            ),
            _MapLabel(
              left: constraints.maxWidth * .32,
              top: 78,
              city: '',
              station: 'Cirebon',
              active: true,
            ),
            _MapLabel(
              left: constraints.maxWidth * .52,
              top: 116,
              city: '',
              station: 'Purwokerto',
              active: true,
              train: true,
              pulse: _motion,
            ),
            Positioned(
              right: 9,
              top: 112,
              child: Text(
                'Yogyakarta',
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: AppColors.navy),
              ),
            ),
            Positioned(
              left: constraints.maxWidth * .89 - 6.5,
              top: 136,
              child: const _MapMarker(active: false, train: false),
            ),
          ],
        );
      },
    );
  }
}

class _MapLabel extends StatelessWidget {
  const _MapLabel({
    required this.left,
    required this.top,
    required this.city,
    required this.station,
    required this.active,
    this.train = false,
    this.pulse,
  });

  final double left;
  final double top;
  final String city;
  final String station;
  final bool active;
  final bool train;
  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (city.isNotEmpty)
            Text(
              city,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF729487),
                fontWeight: FontWeight.w400,
              ),
            ),
          Row(
            children: [
              if (train && pulse != null)
                AnimatedBuilder(
                  animation: pulse!,
                  builder: (context, child) {
                    final wave = .5 + .5 * math.sin(pulse!.value * math.pi * 2);
                    return Transform.scale(
                      scale: 1 + wave * .06,
                      child: _MapMarker(
                        active: active,
                        train: true,
                        glow: wave,
                      ),
                    );
                  },
                )
              else
                _MapMarker(active: active, train: false),
              const SizedBox(width: 4),
              Text(
                station,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppColors.navy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({required this.active, required this.train, this.glow = 0});

  final bool active;
  final bool train;
  final double glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: train ? 34 : 13,
      height: train ? 34 : 13,
      decoration: BoxDecoration(
        color: active ? AppColors.kaiBlue : const Color(0xFF9EAAC8),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 3),
        boxShadow: train
            ? [
                BoxShadow(
                  color: Color.fromRGBO(56, 113, 243, .22 + glow * .18),
                  blurRadius: 14 + glow * 9,
                  spreadRadius: 5 + glow * 4,
                ),
              ]
            : null,
      ),
      child: train
          ? const Icon(Icons.train_rounded, size: 18, color: AppColors.white)
          : null,
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: AppColors.kaiBlue),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 48, child: VerticalDivider(width: 12));
  }
}

class _JourneyProgressCard extends StatelessWidget {
  const _JourneyProgressCard({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12275F), Color(0xFF1C3378)],
        ),
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.white,
                  size: 31,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Next stop: '),
                          TextSpan(
                            text: journey.nextStop,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFC2CCEB),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '${journey.minutesToNextStop} min',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(color: AppColors.white),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.train_outlined,
                          color: Color(0xFFC2CCEB),
                          size: 19,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            journey.platform,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: const Color(0xFFC2CCEB)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                'Journey completed',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFC2CCEB),
                ),
              ),
              const Spacer(),
              Text(
                '${(journey.progress * 100).round()}%',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppColors.white),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: journey.progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: const Color(0xFF415588),
            color: const Color(0xFF3C72F5),
          ),
        ],
      ),
    );
  }
}

class _StationTimeline extends StatelessWidget {
  const _StationTimeline({required this.stations});

  final List<JourneyStation> stations;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        children: List.generate(stations.length, (index) {
          final station = stations[index];
          return _StationRow(
            station: station,
            first: index == 0,
            last: index == stations.length - 1,
          );
        }),
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({
    required this.station,
    required this.first,
    required this.last,
  });

  final JourneyStation station;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final departed = station.status == StationStatus.departed;
    final next = station.status == StationStatus.nextStop;
    final activeColor = next ? AppColors.kaiBlue : AppColors.navy;
    return SizedBox(
      height: 76,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!first)
                  Positioned(
                    top: 0,
                    bottom: 38,
                    child: Container(
                      width: 2,
                      color: departed || next
                          ? AppColors.kaiBlue
                          : const Color(0xFFD3DAEB),
                    ),
                  ),
                if (!last)
                  Positioned(
                    top: 38,
                    bottom: 0,
                    child: Container(
                      width: 2,
                      color: departed
                          ? AppColors.kaiBlue
                          : const Color(0xFFD3DAEB),
                    ),
                  ),
                Container(
                  width: next ? 28 : 22,
                  height: next ? 28 : 22,
                  decoration: BoxDecoration(
                    color: departed ? AppColors.kaiBlue : AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: next
                          ? AppColors.kaiBlue
                          : departed
                          ? AppColors.kaiBlue
                          : const Color(0xFFC5CFE3),
                      width: next ? 3 : 2,
                    ),
                  ),
                  child: departed
                      ? const Icon(
                          Icons.check,
                          size: 15,
                          color: AppColors.white,
                        )
                      : next
                      ? const Center(
                          child: CircleAvatar(
                            radius: 4,
                            backgroundColor: AppColors.kaiBlue,
                          ),
                        )
                      : const Center(
                          child: CircleAvatar(
                            radius: 3,
                            backgroundColor: Color(0xFFC5CFE3),
                          ),
                        ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: last
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color(0xFFE8ECF5)),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          station.name,
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(color: activeColor),
                        ),
                        Text(
                          switch (station.status) {
                            StationStatus.departed => 'Departed',
                            StationStatus.nextStop => 'Next stop',
                            StationStatus.destination => 'Your destination',
                          },
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: const Color(0xFF8291B3)),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    station.scheduledTime,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: next ? AppColors.kaiBlue : AppColors.navy,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _UnlockTeaser extends StatelessWidget {
  const _UnlockTeaser({
    required this.currentDistance,
    required this.rewardDistance,
    required this.complete,
  });

  final int currentDistance;
  final int rewardDistance;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final before = complete
        ? currentDistance - rewardDistance
        : currentDistance;
    final after = before + rewardDistance;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF3F0FF), Color(0xFFF7F8FF)],
        ),
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: complete ? AppColors.gold : const Color(0xFFE7B13A),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(color: Color(0x44E3A919), blurRadius: 12),
              ],
            ),
            child: Icon(
              complete ? Icons.workspace_premium_rounded : Icons.lock_rounded,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  complete ? 'Achievement unlocked' : 'Almost there!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Arrive in Yogyakarta to unlock Yogyakarta Explorer',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF687CAC),
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.goldSurface,
                  borderRadius: AppRadii.chip,
                ),
                child: Text(
                  '+$rewardDistance KM',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF9A6B00),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$before → $after KM',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF687CAC),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JourneyAssistantCard extends StatelessWidget {
  const _JourneyAssistantCard({
    required this.minutes,
    required this.station,
    required this.reminderEnabled,
    required this.onGuide,
    required this.onReminder,
  });

  final int minutes;
  final String station;
  final bool reminderEnabled;
  final VoidCallback onGuide;
  final VoidCallback onReminder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFE5EBF7)),
        boxShadow: AppShadows.softCard,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ConductorAvatar(),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$station in $minutes min.',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                ),
                Text(
                  'Want tips for the station?',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onGuide,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Station Guide'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.kaiBlue,
                        visualDensity: VisualDensity.compact,
                        shape: const StadiumBorder(),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: onReminder,
                      icon: Icon(
                        reminderEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        size: 18,
                      ),
                      label: Text(
                        reminderEnabled
                            ? 'Reminder on'
                            : 'Notify before arrival',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: reminderEnabled
                            ? AppColors.success
                            : AppColors.kaiBlue,
                        visualDensity: VisualDensity.compact,
                        shape: const StadiumBorder(),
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

class _ConductorAvatar extends StatelessWidget {
  const _ConductorAvatar();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Asisten kondektur perjalanan',
      child: Container(
        width: 58,
        height: 58,
        decoration: const BoxDecoration(
          color: Color(0xFFE7EDFF),
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/images/live_journey/conductor_avatar.webp',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
    );
  }
}

class _DemoArrivalControl extends StatelessWidget {
  const _DemoArrivalControl({required this.completed, required this.onPressed});

  final bool completed;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.science_outlined, size: 17, color: AppColors.gray),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Pitch demo control · simulated data',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: PrimaryGradientButton(
            label: completed
                ? 'Replay Achievement'
                : 'Simulate arrival in Yogyakarta',
            leadingIcon: completed
                ? Icons.replay_rounded
                : Icons.play_circle_outline_rounded,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: onPressed,
          ),
        ),
      ],
    );
  }
}

class _JavaRoutePainter extends CustomPainter {
  _JavaRoutePainter(this.motion) : super(repaint: motion);

  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final traveled = Path()
      ..moveTo(size.width * .088, size.height * .30)
      ..cubicTo(
        size.width * .17,
        size.height * .46,
        size.width * .27,
        size.height * .36,
        size.width * .338,
        size.height * .445,
      )
      ..cubicTo(
        size.width * .43,
        size.height * .46,
        size.width * .49,
        size.height * .60,
        size.width * .567,
        size.height * .70,
      );
    canvas.drawPath(
      traveled,
      Paint()
        ..color = AppColors.kaiBlue
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final metric = traveled.computeMetrics().first;
    final head = metric.length * motion.value;
    final shimmer = metric.extractPath(
      math.max(0, head - 32),
      math.min(metric.length, head + 10),
    );
    canvas.drawPath(
      shimmer,
      Paint()
        ..color = const Color(0xBFFFFFFF)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final remaining = Path()
      ..moveTo(size.width * .567, size.height * .70)
      ..quadraticBezierTo(
        size.width * .72,
        size.height * .68,
        size.width * .89,
        size.height * .75,
      );
    final remainingPaint = Paint()
      ..color = const Color(0xFF98A6C9)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final remainingMetric = remaining.computeMetrics().first;
    for (
      var distance = 5.0;
      distance < remainingMetric.length;
      distance += 15
    ) {
      canvas.drawPath(
        remainingMetric.extractPath(
          distance,
          math.min(distance + 7, remainingMetric.length),
        ),
        remainingPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JavaRoutePainter oldDelegate) => false;
}

void _showStationGuide(BuildContext context, Journey journey) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _StationGuideSheet(journey: journey),
  );
}

class _StationGuideSheet extends ConsumerStatefulWidget {
  const _StationGuideSheet({required this.journey});

  final Journey journey;

  @override
  ConsumerState<_StationGuideSheet> createState() => _StationGuideSheetState();
}

class _StationGuideSheetState extends ConsumerState<_StationGuideSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    )..forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reminderEnabled = ref.watch(
      demoControllerProvider.select((state) => state.arrivalReminderEnabled),
    );
    final preferences = ref.watch(
      demoControllerProvider.select((state) => state.smartJourneyPreferences),
    );
    final railFoodOffer = ref.watch(
      demoControllerProvider.select(
        (state) => state.partnerOfferById(railFoodJourneyOffer.id),
      ),
    );
    final journey = widget.journey;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .84,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GuideReveal(
              animation: _entrance,
              interval: const Interval(0, .45, curve: Curves.easeOutCubic),
              child: _StationGuideHero(journey: journey),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              child: Column(
                children: [
                  _GuideReveal(
                    animation: _entrance,
                    interval: const Interval(.18, .62, curve: Curves.easeOut),
                    child: _GuideItem(
                      icon: Icons.train_outlined,
                      title: 'Kedatangan',
                      detail:
                          '${journey.platform} in approximately ${journey.minutesToNextStop} minutes',
                    ),
                  ),
                  const SizedBox(height: 10),
                  _GuideReveal(
                    animation: _entrance,
                    interval: const Interval(.32, .76, curve: Curves.easeOut),
                    child: const _GuideItem(
                      icon: Icons.restaurant_outlined,
                      title: 'Fasilitas stasiun',
                      detail:
                          'Waiting area, toilets, prayer room, and local food court',
                    ),
                  ),
                  const SizedBox(height: 10),
                  _GuideReveal(
                    animation: _entrance,
                    interval: const Interval(.46, .88, curve: Curves.easeOut),
                    child: _GuideItem(
                      icon: Icons.auto_awesome_rounded,
                      title: 'Smart Journey personal',
                      detail: preferences.activeLabels.isEmpty
                          ? 'Panduan perjalanan standar aktif'
                          : preferences.activeLabels.join(' · '),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (railFoodOffer != null)
                    _GuideReveal(
                      animation: _entrance,
                      interval: const Interval(.52, .94, curve: Curves.easeOut),
                      child: _RailFoodOfferCard(
                        offer: railFoodOffer,
                        onAdd: () => ref
                            .read(demoControllerProvider.notifier)
                            .addPartnerOfferToJourney(railFoodOffer.id),
                      ),
                    ),
                  const SizedBox(height: 14),
                  _GuideReveal(
                    animation: _entrance,
                    interval: const Interval(.58, 1, curve: Curves.easeOut),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: AppRadii.compactCard,
                        border: Border.all(color: const Color(0xFFE2E9F8)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.kaiBlue,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Local demo information — not live station data.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => ref
                                  .read(demoControllerProvider.notifier)
                                  .toggleArrivalReminder(),
                              icon: Icon(
                                reminderEnabled
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_none_rounded,
                              ),
                              label: Text(
                                reminderEnabled
                                    ? 'Pengingat kedatangan aktif'
                                    : 'Ingatkan sebelum tiba',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailFoodOfferCard extends StatelessWidget {
  const _RailFoodOfferCard({required this.offer, required this.onAdd});

  final PartnerOffer offer;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final added = offer.status == PartnerOfferStatus.added;
    return Container(
      key: const Key('railfood-partner-offer'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: AppRadii.compactCard,
        border: Border.all(color: const Color(0xFFFFDDA3)),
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
                  color: Color(0xFFFFEBC8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: Color(0xFFB86912),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rekomendasi RailFood',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF9B5A13),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      offer.title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                    ),
                  ],
                ),
              ),
              Text(
                offer.priceLabel.split(' ·').first,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            offer.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 5),
          Text(
            '${offer.fulfillmentLabel} · data contoh',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF7A6C58)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('add-railfood-offer'),
              onPressed: added ? null : onAdd,
              icon: Icon(
                added ? Icons.check_circle_rounded : Icons.add_rounded,
              ),
              label: Text(
                added ? 'Ditambahkan ke perjalanan' : 'Tambahkan ke perjalanan',
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Simulasi partner offer · tanpa pemesanan atau pembayaran nyata.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.gray,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _StationGuideHero extends StatelessWidget {
  const _StationGuideHero({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 205,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/live_journey/java_map_base.webp',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xE8263EA1), Color(0x553F72EA)],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: .55),
                  borderRadius: AppRadii.chip,
                ),
              ),
            ),
          ),
          Positioned(
            top: 18,
            right: 12,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: 'Tutup panduan stasiun',
              icon: const Icon(Icons.close_rounded, color: AppColors.white),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCF7E8),
                    borderRadius: AppRadii.chip,
                  ),
                  child: const Text(
                    'NEXT STOP',
                    style: TextStyle(
                      color: Color(0xFF168A5A),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${journey.nextStop} Station Guide',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.white,
                    fontSize: 26,
                  ),
                ),
                Text(
                  '${journey.minutesToNextStop} min · ${journey.platform}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFFE7ECFF),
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

class _GuideReveal extends StatelessWidget {
  const _GuideReveal({
    required this.animation,
    required this.interval,
    required this.child,
  });

  final Animation<double> animation;
  final Interval interval;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: animation, curve: interval);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .08),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  const _GuideItem({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.compactCard,
        border: Border.all(color: const Color(0xFFE4EAF7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1F4A91),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.softBlue,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.kaiBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(detail, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
