import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../data/models/engagement.dart';
import '../../../data/models/loyalty_wallet.dart';
import '../../../shared/state/demo_state.dart';
import '../../tickets/presentation/smart_journey_preferences_sheet.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  var _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recorded) return;
    _recorded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(demoControllerProvider.notifier).recordAccountViewed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);
    return ColoredBox(
      color: const Color(0xFFF5F7FB),
      child: CustomScrollView(
        key: const PageStorageKey('account-scroll'),
        slivers: [
          SliverToBoxAdapter(child: _AccountHeader(state: state)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 88),
            sliver: SliverList.list(
              children: [
                _MetricStrip(state: state),
                const SizedBox(height: 20),
                _SectionLabel(title: 'Perjalanan sekarang'),
                const SizedBox(height: 9),
                _JourneyCard(
                  state: state,
                  onTap: () => context.push(AppRoutes.ticketsPath),
                ),
                const SizedBox(height: 20),
                _SectionLabel(
                  title: 'Smart Journey',
                  action: 'Kelola',
                  onAction: () =>
                      showSmartJourneyPreferencesSheet(context, ref),
                ),
                const SizedBox(height: 9),
                _SmartJourneyCard(state: state),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'Loyalty & koleksi'),
                const SizedBox(height: 9),
                _ActionPanel(
                  children: [
                    _ActionRow(
                      key: const Key('account-rewards-action'),
                      icon: Icons.wallet_giftcard_rounded,
                      title: 'Rewards Wallet',
                      subtitle: _rewardSummary(state),
                      onTap: () {
                        ref
                            .read(demoControllerProvider.notifier)
                            .recordRewardViewed();
                        context.push(AppRoutes.rewardsPath);
                      },
                    ),
                    _ActionRow(
                      icon: Icons.military_tech_rounded,
                      title: 'Achievement & badge',
                      subtitle: state.isJourneyComplete
                          ? '2 badge diperoleh · milestone berikutnya 1.000 KM'
                          : '1 badge diperoleh · 73 KM menuju milestone',
                      onTap: () =>
                          context.go(AppRoutes.jelajahCollectionLocation),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'Aktivitas tersimpan'),
                const SizedBox(height: 9),
                _SavedActivityCard(state: state),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'Ajak teman'),
                const SizedBox(height: 9),
                _ReferralCard(onCopy: _copyReferralCode),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'Privasi & bantuan'),
                const SizedBox(height: 9),
                _ActionPanel(
                  children: [
                    _ActionRow(
                      icon: Icons.tune_rounded,
                      title: 'Personalisasi perjalanan',
                      subtitle: 'Data preferensi tersimpan lokal di perangkat',
                      onTap: () =>
                          showSmartJourneyPreferencesSheet(context, ref),
                    ),
                    _ActionRow(
                      icon: Icons.info_outline_rounded,
                      title: 'Tentang data demo',
                      subtitle:
                          'Jadwal, reward, dan benefit bukan data operasional',
                      onTap: () => _showDemoDataSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionLabel(title: 'Mode Demo'),
                const SizedBox(height: 9),
                _ActionPanel(
                  children: [
                    _ActionRow(
                      key: const Key('account-reset-demo-action'),
                      icon: Icons.restart_alt_rounded,
                      title: 'Atur ulang demo',
                      subtitle:
                          'Kembalikan perjalanan, reward, dan game ke kondisi awal',
                      onTap: _confirmResetDemo,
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

  Future<void> _copyReferralCode() async {
    const code = 'RINA-JELAJAH';
    ref.read(demoControllerProvider.notifier).recordReferralCodeCopied();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Kode RINA-JELAJAH disalin.')),
      );
    await Clipboard.setData(const ClipboardData(text: code));
  }

  Future<void> _confirmResetDemo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('reset-demo-dialog'),
        title: const Text('Atur ulang seluruh demo?'),
        content: const Text(
          'Perjalanan, reward, wallet, daily check-in, percakapan Loko, '
          'Rail Adventure, dan Rail Rush akan kembali ke kondisi awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm-reset-demo'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Atur ulang'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(demoControllerProvider.notifier).resetDemo();
    if (!mounted) return;
    context.go(AppRoutes.homePath);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Demo dikembalikan ke kondisi awal.')),
      );
  }

  static String _rewardSummary(DemoState state) {
    final available = state.loyaltyWallet
        .rewardsWithStatus(RewardStatus.available)
        .length;
    return '$available tersedia · ${state.railPoints} Poin Rail';
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('account-header'),
    padding: EdgeInsets.fromLTRB(
      22,
      MediaQuery.paddingOf(context).top + 20,
      22,
      22,
    ),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF3421B4), Color(0xFF784CE0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
    ),
    child: Row(
      children: [
        Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x24FFFFFF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xAAFFFFFF), width: 2),
          ),
          child: Text(
            'R',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rina',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x22FFFFFF),
                  borderRadius: AppRadii.chip,
                ),
                child: Text(
                  'Explorer Lv.3',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFFFFDC7A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Pengaturan akun',
          onPressed: () => _showDemoDataSheet(context),
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color(0x1FFFFFFF),
          ),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
  );
}

class _MetricStrip extends StatelessWidget {
  const _MetricStrip({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('account-metrics'),
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE1E6F0)),
    ),
    child: Row(
      children: [
        _Metric(value: '${state.railPoints}', label: 'Poin Rail'),
        const _MetricDivider(),
        _Metric(value: '${state.distanceKm}', label: 'KM Jelajah'),
        const _MetricDivider(),
        _Metric(value: '${state.dailyEngagement.streak}', label: 'Hari streak'),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: const Color(0xFF73809A)),
        ),
      ],
    ),
  );
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 32,
    child: VerticalDivider(color: Color(0xFFE2E7F0)),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
    ],
  );
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.state, required this.onTap});

  final DemoState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      key: const Key('account-ticket-action'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE0E5EF)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: Color(0xFFE8EDFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.train_rounded, color: AppColors.kaiBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Taksaka 84',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    state.isJourneyComplete
                        ? 'Jakarta → Yogyakarta · selesai'
                        : 'Jakarta → Yogyakarta · perjalanan aktif',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF687690),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF7B879C)),
          ],
        ),
      ),
    ),
  );
}

class _SmartJourneyCard extends StatelessWidget {
  const _SmartJourneyCard({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final labels = state.smartJourneyPreferences.activeLabels;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD8E1FA)),
      ),
      child: Column(
        children: [
          _InfoLine(
            icon: Icons.route_rounded,
            title: '${labels.length} preferensi aktif',
            subtitle: labels.isEmpty ? 'Belum diatur' : labels.join(' · '),
          ),
          const SizedBox(height: 12),
          _InfoLine(
            icon: Icons.notifications_outlined,
            title: state.arrivalReminderEnabled
                ? 'Pengingat kedatangan aktif'
                : 'Pengingat kedatangan belum aktif',
            subtitle: 'Sinkron dengan Live Journey demo',
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: AppColors.kaiBlue, size: 21),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: const Color(0xFF6E7B93)),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE0E5EF)),
    ),
    child: Column(
      children: [
        for (var index = 0; index < children.length; index++) ...[
          children[index],
          if (index != children.length - 1)
            const Divider(height: 1, indent: 62, color: Color(0xFFE3E7EF)),
        ],
      ],
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDF1FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.kaiBlue, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF6F7C94),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF8792A5)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SavedActivityCard extends StatelessWidget {
  const _SavedActivityCard({required this.state});

  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final inspirationSaved = state.isJourneyIdeaSaved(bandungJourneyIdea.id);
    return _ActionPanel(
      children: [
        _ActionRow(
          icon: Icons.bookmark_outline_rounded,
          title: 'Inspirasi Bandung',
          subtitle: inspirationSaved ? 'Tersimpan' : 'Belum disimpan',
          onTap: () => context.go(AppRoutes.jelajahExploreLocation),
        ),
        _ActionRow(
          icon: Icons.event_outlined,
          title: 'Mudik Journey',
          subtitle: state.mudikJourneyStarted
              ? '${state.mudikJourneyProgress}/3 aktivitas selesai'
              : 'Challenge belum dimulai',
          onTap: () => context.go(AppRoutes.jelajahExploreLocation),
        ),
        _ActionRow(
          icon: Icons.sports_esports_outlined,
          title: 'Progress game',
          subtitle:
              'Rail Adventure ${state.trainRunnerBestScore} · Rail Rush ${state.railRushStationStampIds.length}/5',
          onTap: () => context.go(AppRoutes.jelajahExploreLocation),
        ),
      ],
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({required this.onCopy});

  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('account-referral-card'),
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF6E2),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFFFE2A0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bagikan kode perjalananmu',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '50 Poin Rail setelah teman menyelesaikan perjalanan pertama.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: const Color(0xFF6E684F)),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 46,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'RINA-JELAJAH',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              key: const Key('copy-referral-code'),
              tooltip: 'Salin kode referral',
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Program dan reward referral masih berupa simulasi.',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: const Color(0xFF857758)),
        ),
      ],
    ),
  );
}

void _showDemoDataSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang prototype',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Jadwal, Poin Rail, referral, reward, rekomendasi Loko, dan benefit partner adalah data demonstrasi. Preferensi dan progres disimpan lokal pada perangkat ini.',
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Mengerti'),
            ),
          ),
        ],
      ),
    ),
  );
}
