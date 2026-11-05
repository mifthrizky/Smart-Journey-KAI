import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/journey.dart';
import '../../../data/models/smart_journey.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/compact_journey_header.dart';
import 'smart_journey_preferences_sheet.dart';

const _ticketsBackground = Color(0xFFF4F6FA);
const _ticketsMuted = Color(0xFF66738C);
const _ticketsLine = Color(0xFFDCE2EC);

class MyTicketsScreen extends ConsumerStatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  ConsumerState<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends ConsumerState<MyTicketsScreen> {
  bool _viewRecorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewRecorded) return;
    _viewRecorded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(demoControllerProvider.notifier).recordTicketOpened();
      }
    });
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);

    return ColoredBox(
      color: _ticketsBackground,
      child: CustomScrollView(
        key: const Key('my-tickets-scroll'),
        slivers: [
          SliverToBoxAdapter(
            child: _JourneyTicketHero(
              journey: state.journey,
              completed: state.isJourneyComplete,
              onBack: _goBack,
              onOpenJourney: () => context.push(AppRoutes.liveJourneyPath),
              onShowTicket: () => _showETicket(context, state.journey),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              20,
              AppSpacing.pageHorizontal,
              88,
            ),
            sliver: SliverList.list(
              children: [
                _SmartJourneySection(
                  preferences: state.smartJourneyPreferences,
                  completed: state.isJourneyComplete,
                  onEdit: () => showSmartJourneyPreferencesSheet(context, ref),
                ),
                const SizedBox(height: 18),
                _TripFacilitiesSection(
                  onOpenRailFood: () => context.push(AppRoutes.liveJourneyPath),
                ),
                const SizedBox(height: 24),
                const _DemoNotice(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyTicketHero extends StatelessWidget {
  const _JourneyTicketHero({
    required this.journey,
    required this.completed,
    required this.onBack,
    required this.onOpenJourney,
    required this.onShowTicket,
  });

  final Journey journey;
  final bool completed;
  final VoidCallback onBack;
  final VoidCallback onOpenJourney;
  final VoidCallback onShowTicket;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('journey-ticket-hero'),
      children: [
        _EntranceReveal(
          verticalOffset: -6,
          child: _TicketsHeader(
            journey: journey,
            completed: completed,
            onBack: onBack,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal,
          ),
          child: _EntranceReveal(
            verticalOffset: 14,
            duration: const Duration(milliseconds: 280),
            child: _ActiveTicketCard(
              journey: journey,
              completed: completed,
              onOpenJourney: onOpenJourney,
              onShowTicket: onShowTicket,
            ),
          ),
        ),
      ],
    );
  }
}

class _TicketsHeader extends StatelessWidget {
  const _TicketsHeader({
    required this.journey,
    required this.completed,
    required this.onBack,
  });

  final Journey journey;
  final bool completed;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return CompactJourneyHeader(
      headerKey: const Key('tickets-header'),
      backButtonKey: const Key('tickets-back-button'),
      titleKey: const Key('tickets-header-title'),
      subtitleKey: const Key('tickets-header-subtitle'),
      title: 'Tiket Saya',
      subtitle: completed
          ? 'Perjalanan Rina · selesai'
          : 'Perjalanan Rina · hari ini, ${journey.departureTime}',
      onBack: onBack,
      trailing: _HeaderJourneyStatus(completed: completed),
    );
  }
}

class _HeaderJourneyStatus extends StatelessWidget {
  const _HeaderJourneyStatus({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('tickets-header-status'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.white.withValues(alpha: .16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: completed
                  ? const Color(0xFFC9D7F1)
                  : const Color(0xFF70D39A),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            completed ? 'Selesai' : '1 aktif',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntranceReveal extends StatelessWidget {
  const _EntranceReveal({
    required this.child,
    required this.verticalOffset,
    this.duration = const Duration(milliseconds: 240),
  });

  final Widget child;
  final double verticalOffset;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, verticalOffset * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _ActiveTicketCard extends StatelessWidget {
  const _ActiveTicketCard({
    required this.journey,
    required this.completed,
    required this.onOpenJourney,
    required this.onShowTicket,
  });

  final Journey journey;
  final bool completed;
  final VoidCallback onOpenJourney;
  final VoidCallback onShowTicket;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('active-ticket-card'),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E5EE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10102765),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 18, 17, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.train_rounded,
                      size: 20,
                      color: AppColors.kaiBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        journey.serviceLabel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.1,
                            ),
                      ),
                    ),
                    _JourneyStatus(completed: completed),
                  ],
                ),
                const SizedBox(height: 23),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StationTime(
                      time: journey.departureTime,
                      city: journey.originCity,
                      station: journey.originStation,
                      alignEnd: false,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(9, 5, 9, 0),
                        child: _RouteLine(completed: completed),
                      ),
                    ),
                    _StationTime(
                      time: journey.arrivalTime,
                      city: journey.destinationCity,
                      station: 'Tugu',
                      alignEnd: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const _TicketPerforation(),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: _TicketFact(
                        label: 'Kode booking',
                        value: 'JN84YK',
                      ),
                    ),
                    Expanded(
                      child: _TicketFact(
                        label: 'Kereta / Kursi',
                        value: 'Eks 2 · 7A',
                      ),
                    ),
                    Expanded(
                      child: _TicketFact(
                        label: 'Penumpang',
                        value: 'Rina',
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    key: const Key('ticket-live-journey-button'),
                    onPressed: onOpenJourney,
                    icon: const Icon(Icons.route_rounded, size: 19),
                    label: Text(
                      completed
                          ? 'Putar ulang perjalanan'
                          : 'Buka perjalanan langsung',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.kaiBlue,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  key: const Key('show-e-ticket-button'),
                  onPressed: onShowTicket,
                  icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                  label: const Text('Tampilkan e-ticket'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.kaiBlue,
                    minimumSize: const Size.fromHeight(44),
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

class _JourneyStatus extends StatelessWidget {
  const _JourneyStatus({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final color = completed ? AppColors.gray : AppColors.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          completed ? Icons.check_circle_rounded : Icons.schedule_rounded,
          color: color,
          size: 17,
        ),
        const SizedBox(width: 5),
        Text(
          completed ? 'Selesai' : 'Tepat waktu',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '7 jam 10 mnt',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: _ticketsMuted,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const _RouteDot(),
            Expanded(
              child: Container(height: 2, color: const Color(0xFFB7C6F2)),
            ),
            Icon(
              completed
                  ? Icons.check_circle_rounded
                  : Icons.directions_railway_filled_rounded,
              color: AppColors.kaiBlue,
              size: 20,
            ),
            Expanded(
              child: Container(height: 2, color: const Color(0xFFB7C6F2)),
            ),
            const _RouteDot(),
          ],
        ),
      ],
    );
  }
}

class _RouteDot extends StatelessWidget {
  const _RouteDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: AppColors.kaiBlue,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _StationTime extends StatelessWidget {
  const _StationTime({
    required this.time,
    required this.city,
    required this.station,
    required this.alignEnd,
  });

  final String time;
  final String city;
  final String station;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            time,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.navy,
              fontSize: 24,
              height: 1.05,
              letterSpacing: -.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 7),
          Text(
            city,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            station,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: _ticketsMuted),
          ),
        ],
      ),
    );
  }
}

class _TicketPerforation extends StatelessWidget {
  const _TicketPerforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-7, 0),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: _ticketsBackground,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 14, height: 14),
            ),
          ),
          const Expanded(child: CustomPaint(painter: _DashedLinePainter())),
          Transform.translate(
            offset: const Offset(7, 0),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: _ticketsBackground,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 14, height: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ticketsLine
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 5.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0, size.width), y),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TicketFact extends StatelessWidget {
  const _TicketFact({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: _ticketsMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
            letterSpacing: .2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SmartJourneySection extends StatelessWidget {
  const _SmartJourneySection({
    required this.preferences,
    required this.completed,
    required this.onEdit,
  });

  final SmartJourneyPreferences preferences;
  final bool completed;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final interests = <String>[
      if (preferences.culinary) 'kuliner',
      if (preferences.cultureAndDestinations) 'budaya & destinasi',
      if (preferences.calmTravel) 'perjalanan tenang',
    ];
    return Semantics(
      container: true,
      label: 'Smart Journey aktif',
      child: Container(
        key: const Key('smart-journey-card'),
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFDCE5F5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A173B73),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Journey aktif',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${interests.length} preferensi untuk perjalanan ini',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: _ticketsMuted,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('replay-smart-journey-setup'),
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.kaiBlue,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Kelola'),
                ),
              ],
            ),
            const SizedBox(height: 13),
            _SmartJourneyBenefit(
              icon: Icons.tune_rounded,
              title: interests.isEmpty
                  ? 'Pilih minat perjalanan'
                  : _sentenceList(interests),
              subtitle: completed
                  ? 'Tetap digunakan saat perjalanan diputar ulang'
                  : 'Loko menyesuaikan rekomendasi untukmu',
            ),
            const SizedBox(height: 10),
            _SmartJourneyBenefit(
              icon: preferences.arrivalReminder
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_rounded,
              title: preferences.arrivalReminder
                  ? 'Pengingat kedatangan aktif'
                  : 'Pengingat kedatangan belum aktif',
              subtitle: preferences.arrivalReminder
                  ? 'Terhubung dengan perjalanan langsung'
                  : 'Aktifkan agar tidak melewatkan stasiun tujuan',
            ),
          ],
        ),
      ),
    );
  }

  String _sentenceList(List<String> values) {
    if (values.length <= 1) return values.join();
    return '${values.sublist(0, values.length - 1).join(', ')} & ${values.last}';
  }
}

class _SmartJourneyBenefit extends StatelessWidget {
  const _SmartJourneyBenefit({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.kaiBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _ticketsMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TripFacilitiesSection extends StatelessWidget {
  const _TripFacilitiesSection({required this.onOpenRailFood});

  final VoidCallback onOpenRailFood;

  @override
  Widget build(BuildContext context) {
    const items = <_FacilityInfo>[
      _FacilityInfo(
        id: 'railfood',
        icon: Icons.restaurant_outlined,
        title: 'RailFood',
        summary: 'Pesan dari perjalanan langsung',
        description:
            'Pilihan menu demo tersedia melalui Station Guide di perjalanan langsung.',
        actionLabel: 'Buka perjalanan langsung',
      ),
      _FacilityInfo(
        id: 'bagasi',
        icon: Icons.luggage_outlined,
        title: 'Bagasi',
        summary: 'Informasi barang bawaan',
        description:
            'Ketentuan dan kapasitas bagasi belum terhubung ke data operasional. Periksa kembali melalui kanal resmi.',
      ),
      _FacilityInfo(
        id: 'wifi',
        icon: Icons.wifi_rounded,
        title: 'Wi-Fi',
        summary: 'Ketersediaan dapat berbeda',
        description:
            'Informasi konektivitas ini merupakan contoh. Ketersediaan aktual dapat berbeda pada setiap rangkaian.',
      ),
      _FacilityInfo(
        id: 'power',
        icon: Icons.power_rounded,
        title: 'Daya',
        summary: 'Fasilitas dekat kursi',
        description:
            'Lokasi dan ketersediaan sumber daya ditampilkan sebagai data contoh untuk prototype.',
      ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fasilitas perjalanan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Ketuk fasilitas untuk melihat detail',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: _ticketsMuted),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: _FacilityItem(
                    info: item,
                    onTap: () => _showFacilityDetails(
                      context,
                      item,
                      onOpenRailFood: onOpenRailFood,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FacilityItem extends StatelessWidget {
  const _FacilityItem({required this.info, required this.onTap});

  final _FacilityInfo info;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Lihat detail ${info.title}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('facility-${info.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 70),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(info.icon, color: AppColors.kaiBlue, size: 22),
                  const SizedBox(height: 7),
                  Text(
                    info.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _ticketsMuted,
                      fontWeight: FontWeight.w700,
                    ),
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

class _FacilityInfo {
  const _FacilityInfo({
    required this.id,
    required this.icon,
    required this.title,
    required this.summary,
    required this.description,
    this.actionLabel,
  });

  final String id;
  final IconData icon;
  final String title;
  final String summary;
  final String description;
  final String? actionLabel;
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline_rounded, size: 16, color: _ticketsMuted),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            'Data tiket dan fasilitas merupakan simulasi, bukan data operasional langsung.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: _ticketsMuted, height: 1.4),
          ),
        ),
      ],
    );
  }
}

Future<void> _showETicket(BuildContext context, Journey journey) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _JourneySheet(
      key: const Key('e-ticket-sheet'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: AppColors.kaiBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'E-ticket perjalanan',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      journey.serviceLabel,
                      style: Theme.of(
                        sheetContext,
                      ).textTheme.bodyMedium?.copyWith(color: _ticketsMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                tooltip: 'Tutup e-ticket',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 168,
              height: 168,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _ticketsLine),
              ),
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _DemoTicketCodePainter()),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.train_rounded,
                        color: AppColors.kaiBlue,
                        size: 23,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${journey.originStation} → ${journey.destinationCity} Tugu',
            textAlign: TextAlign.center,
            style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hari ini · ${journey.departureTime}–${journey.arrivalTime}',
            textAlign: TextAlign.center,
            style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
              color: _ticketsMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Expanded(
                child: _TicketFact(label: 'Kode booking', value: 'JN84YK'),
              ),
              Expanded(
                child: _TicketFact(label: 'Penumpang', value: 'Rina'),
              ),
              Expanded(
                child: _TicketFact(
                  label: 'Kereta / Kursi',
                  value: 'Eks 2 · 7A',
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _DemoDataBanner(
            text: 'E-ticket demo · tidak berlaku untuk boarding',
          ),
        ],
      ),
    ),
  );
}

Future<void> _showFacilityDetails(
  BuildContext context,
  _FacilityInfo info, {
  required VoidCallback onOpenRailFood,
}) async {
  final openJourney = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _JourneySheet(
      key: const Key('facility-detail-sheet'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(info.icon, color: AppColors.kaiBlue, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.title,
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      info.summary,
                      style: Theme.of(
                        sheetContext,
                      ).textTheme.bodyMedium?.copyWith(color: _ticketsMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                tooltip: 'Tutup detail fasilitas',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            info.description,
            style: Theme.of(sheetContext).textTheme.bodyLarge?.copyWith(
              color: AppColors.navy,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          const _DemoDataBanner(
            text: 'Informasi demo · periksa layanan aktual melalui kanal resmi',
          ),
          if (info.actionLabel case final actionLabel?) ...[
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                key: const Key('facility-primary-action'),
                onPressed: () => Navigator.of(sheetContext).pop(true),
                icon: const Icon(Icons.route_rounded, size: 19),
                label: Text(actionLabel),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.kaiBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
  if (openJourney == true && context.mounted) onOpenRailFood();
}

class _JourneySheet extends StatelessWidget {
  const _JourneySheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          22 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD4DAE5),
                borderRadius: AppRadii.chip,
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _DemoDataBanner extends StatelessWidget {
  const _DemoDataBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: Color(0xFF9A641F),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF7B531F),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoTicketCodePainter extends CustomPainter {
  const _DemoTicketCodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const modules = 13;
    final cell = size.shortestSide / modules;
    final paint = Paint()..color = AppColors.navy;
    for (var row = 0; row < modules; row++) {
      for (var column = 0; column < modules; column++) {
        final centerGap = row >= 4 && row <= 8 && column >= 4 && column <= 8;
        final filled = (row * 7 + column * 5 + row * column) % 9 < 4;
        if (!centerGap && filled) {
          final rect = Rect.fromLTWH(
            column * cell + 1.2,
            row * cell + 1.2,
            cell - 2.4,
            cell - 2.4,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(1.4)),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
