import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../data/models/loyalty_wallet.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/primary_gradient_button.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  var _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_recorded) return;
    _recorded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(demoControllerProvider.notifier).recordRewardViewed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(demoControllerProvider).loyaltyWallet;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FC),
        body: SafeArea(
          child: Column(
            children: [
              _WalletHeader(onBack: () => _leaveWallet(context)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: _BalanceCard(wallet: wallet),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: _WalletTabs(),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [
                    _RewardList(
                      rewards: wallet.rewardsWithStatus(RewardStatus.available),
                      emptyTitle: 'Belum ada reward tersedia',
                      emptyMessage:
                          'Selesaikan perjalanan atau challenge untuk membuka benefit.',
                      onTap: (reward) =>
                          _showRewardDetail(context, ref, reward),
                    ),
                    _RewardList(
                      rewards: wallet.rewardsWithStatus(RewardStatus.locked),
                      emptyTitle: 'Semua reward sudah terbuka',
                      emptyMessage:
                          'Lanjutkan perjalanan untuk benefit berikutnya.',
                      onTap: (reward) =>
                          _showRewardDetail(context, ref, reward),
                    ),
                    _RewardList(
                      rewards: wallet.rewardsWithStatus(RewardStatus.redeemed),
                      emptyTitle: 'Belum ada reward digunakan',
                      emptyMessage:
                          'Reward yang dikonfirmasi akan tersimpan di sini.',
                      onTap: (reward) =>
                          _showRewardDetail(context, ref, reward),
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

  void _leaveWallet(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.jelajahCollectionLocation);
    }
  }
}

class _WalletHeader extends StatelessWidget {
  const _WalletHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Kembali',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rewards Wallet',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Benefit perjalanan dan loyalty demo',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});

  final LoyaltyWallet wallet;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: AppRadii.card,
      gradient: const LinearGradient(
        colors: [Color(0xFF173F9D), AppColors.kaiBlue, Color(0xFF6747D9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x332F55E7),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0x22FFFFFF),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.stars_rounded, color: Color(0xFFFFD86C)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saldo Poin Rail',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFDCE4FF),
                ),
              ),
              Text(
                _formatNumber(wallet.balance),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _showTransactions(context, wallet),
          style: TextButton.styleFrom(foregroundColor: AppColors.white),
          child: const Text('Riwayat'),
        ),
      ],
    ),
  );
}

class _WalletTabs extends StatelessWidget {
  const _WalletTabs();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFE8EDFA),
      borderRadius: AppRadii.chip,
    ),
    child: TabBar(
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: const BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.chip,
        boxShadow: [
          BoxShadow(
            color: Color(0x160E2458),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      labelColor: AppColors.navy,
      unselectedLabelColor: AppColors.gray,
      labelStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      tabs: const [
        Tab(key: Key('rewards-tab-available'), text: 'Tersedia'),
        Tab(key: Key('rewards-tab-locked'), text: 'Terkunci'),
        Tab(key: Key('rewards-tab-redeemed'), text: 'Digunakan'),
      ],
    ),
  );
}

class _RewardList extends StatelessWidget {
  const _RewardList({
    required this.rewards,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
  });

  final List<RewardItem> rewards;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<RewardItem> onTap;

  @override
  Widget build(BuildContext context) {
    if (rewards.isEmpty) {
      return _EmptyRewards(title: emptyTitle, message: emptyMessage);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: rewards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final reward = rewards[index];
        return _RewardCard(reward: reward, onTap: () => onTap(reward));
      },
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.reward, required this.onTap});

  final RewardItem reward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = reward.status == RewardStatus.locked;
    return Opacity(
      opacity: locked ? .68 : 1,
      child: Material(
        key: Key('reward-${reward.id}'),
        color: AppColors.white,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _RewardIcon(category: reward.category, locked: locked),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        reward.sourceLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.kaiBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        reward.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
                      ),
                    ],
                  ),
                ),
                Icon(
                  locked
                      ? Icons.lock_outline_rounded
                      : Icons.chevron_right_rounded,
                  color: locked ? AppColors.gray : AppColors.kaiBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RewardIcon extends StatelessWidget {
  const _RewardIcon({required this.category, required this.locked});

  final RewardCategory category;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      RewardCategory.meal => Icons.restaurant_rounded,
      RewardCategory.boarding => Icons.airline_seat_recline_extra_rounded,
      RewardCategory.destination => Icons.map_rounded,
    };
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: locked ? const Color(0xFFF0F2F7) : AppColors.goldSurface,
        borderRadius: AppRadii.compactCard,
      ),
      child: Icon(
        icon,
        color: locked ? AppColors.gray : const Color(0xFFA66D00),
      ),
    );
  }
}

class _EmptyRewards extends StatelessWidget {
  const _EmptyRewards({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wallet_outlined, size: 48, color: Color(0xFF9AA7C5)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.gray),
          ),
        ],
      ),
    ),
  );
}

Future<void> _showRewardDetail(
  BuildContext context,
  WidgetRef ref,
  RewardItem reward,
) async {
  ref.read(demoControllerProvider.notifier).recordRewardViewed();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RewardIcon(
            category: reward.category,
            locked: reward.status == RewardStatus.locked,
          ),
          const SizedBox(height: 14),
          Text(reward.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            reward.description,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 12),
          Chip(label: Text(reward.validityLabel)),
          const SizedBox(height: 8),
          Text(
            'Simulasi benefit · tidak terhubung dengan merchant atau transaksi nyata.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 18),
          if (reward.status == RewardStatus.available)
            SizedBox(
              width: double.infinity,
              child: PrimaryGradientButton(
                key: const Key('redeem-reward-button'),
                label: 'Gunakan voucher',
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: sheetContext,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Gunakan reward?'),
                      content: const Text(
                        'Konfirmasi ini hanya mensimulasikan redemption. Tidak ada merchant atau pembayaran yang dihubungi.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          key: const Key('confirm-redeem-button'),
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          child: const Text('Konfirmasi'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true || !sheetContext.mounted) return;
                  ref
                      .read(demoControllerProvider.notifier)
                      .redeemReward(reward.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
            )
          else
            Text(
              reward.status == RewardStatus.locked
                  ? 'Reward belum memenuhi syarat.'
                  : 'Reward telah digunakan dalam sesi demo ini.',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: reward.status == RewardStatus.locked
                    ? AppColors.gray
                    : AppColors.success,
              ),
            ),
        ],
      ),
    ),
  );
}

void _showTransactions(BuildContext context, LoyaltyWallet wallet) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Poin Rail',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          if (wallet.transactions.isEmpty)
            const Text('Belum ada transaksi poin dalam sesi ini.')
          else
            ...wallet.transactions.map(
              (entry) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.successSurface,
                  child: Icon(Icons.add_rounded, color: AppColors.success),
                ),
                title: Text(entry.title),
                subtitle: Text(entry.sourceLabel),
                trailing: Text(
                  '+${entry.points}',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

String _formatNumber(int value) {
  final digits = value.toString();
  final output = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) output.write('.');
    output.write(digits[index]);
  }
  return output.toString();
}
