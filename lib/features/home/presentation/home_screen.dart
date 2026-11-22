import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/engagement.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/status_pill.dart';

class HomeGamesPromoSession {
  HomeGamesPromoSession({this.hasShown = false});

  bool hasShown;
}

final homeGamesPromoSessionProvider = Provider<HomeGamesPromoSession>(
  (_) => HomeGamesPromoSession(),
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isGamesPromoVisible = false;
  NavigatorState? _promoNavigator;
  Route<void>? _promoRoute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(homeGamesPromoSessionProvider);
      if (session.hasShown) return;
      session.hasShown = true;
      _openGamesPromo();
    });
  }

  Future<void> _openGamesPromo() async {
    if (_isGamesPromoVisible || !mounted) return;
    _isGamesPromoVisible = true;
    final navigator = Navigator.of(context, rootNavigator: true);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final route = RawDialogRoute<void>(
      pageBuilder: (_, _, _) =>
          _GamesPromoDialog(onClose: _closeGamesPromo, onOpenGames: _openGames),
      barrierDismissible: false,
      barrierLabel: 'Promosi Game Perjalanan',
      barrierColor: const Color(0xB8121430),
      transitionDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: .96, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
    _promoNavigator = navigator;
    _promoRoute = route;
    try {
      await navigator.push(route);
    } finally {
      if (identical(_promoRoute, route)) {
        _promoNavigator = null;
        _promoRoute = null;
        _isGamesPromoVisible = false;
      }
    }
  }

  void _closeGamesPromo() {
    final navigator = _promoNavigator;
    if (navigator != null &&
        navigator.mounted &&
        _promoRoute?.isActive == true) {
      navigator.pop();
    }
  }

  void _openGames() {
    _closeGamesPromo();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.jelajahExploreLocation);
    });
  }

  @override
  void dispose() {
    final navigator = _promoNavigator;
    final route = _promoRoute;
    _promoNavigator = null;
    _promoRoute = null;
    _isGamesPromoVisible = false;
    if (navigator != null && route != null && route.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted && route.isActive) navigator.removeRoute(route);
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);
    final controller = ref.read(demoControllerProvider.notifier);
    final distanceProgress = (state.distanceKm / 500).clamp(0.0, 1.0);

    return ColoredBox(
      color: AppColors.white,
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _HomeHeader(customerName: state.customer.name),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: -70,
                  child: _PayCard(
                    railPoints: state.railPoints,
                    level: state.customer.level,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 88),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _ServiceRail(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _NextJourneyCard(
                onOpen: () => context.push(AppRoutes.liveJourneyPath),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _GamesEntryCard(
                onTap: () => context.go(AppRoutes.jelajahExploreLocation),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _ExplorationCard(
                distanceKm: state.distanceKm,
                progress: distanceProgress,
                onTap: () => context.go(AppRoutes.jelajahExploreLocation),
              ),
            ),
            if (state.isJourneyComplete) ...[
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _PostJourneyCard(
                  inspirationSaved: state.isJourneyIdeaSaved(
                    bandungJourneyIdea.id,
                  ),
                  onRewards: () => context.push(AppRoutes.rewardsPath),
                  onSaveInspiration: () =>
                      controller.saveNextJourneyIdea(bandungJourneyIdea.id),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _QuickActions(
                onToday: () => context.go(AppRoutes.jelajahTodayLocation),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                88,
              ),
              child: _JelajahBanner(
                onTap: () => context.go(AppRoutes.jelajahExploreLocation),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GamesEntryCard extends StatelessWidget {
  const _GamesEntryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('home-games-entry'),
      color: Colors.transparent,
      borderRadius: AppRadii.card,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF173A70), Color(0xFF3F2BC7)],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: .24),
                    ),
                  ),
                  child: const Icon(
                    Icons.sports_esports_rounded,
                    color: AppColors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Game Perjalanan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppColors.white),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: AppRadii.chip,
                            ),
                            child: const Text(
                              'NEW',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Rail Adventure  ·  Rail Rush',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFDCE7FF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.kaiBlue,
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

class _GamesPromoDialog extends StatelessWidget {
  const _GamesPromoDialog({required this.onClose, required this.onOpenGames});

  final VoidCallback onClose;
  final VoidCallback onOpenGames;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('home-games-promo-dialog'),
      type: MaterialType.transparency,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minimumHeight = constraints.maxHeight > 48
                ? constraints.maxHeight - 48
                : 0.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minimumHeight),
                child: Center(
                  child: Material(
                    color: AppColors.white,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: BorderRadius.circular(28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 390),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AspectRatio(
                            aspectRatio: 3 / 2,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/images/home/home_games_promo.webp',
                                  key: const Key('home-games-promo-artwork'),
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.high,
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: IconButton.filledTonal(
                                    key: const Key('home-games-promo-close'),
                                    tooltip: 'Tutup promosi game',
                                    onPressed: onClose,
                                    style: IconButton.styleFrom(
                                      backgroundColor: const Color(0xD9FFFFFF),
                                      foregroundColor: AppColors.navy,
                                    ),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                            child: Column(
                              children: [
                                Text(
                                  'Mainkan perjalananmu',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Kumpulkan coin di Rail Adventure atau susun jalur terbaik di Rail Rush.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.gray,
                                        height: 1.4,
                                      ),
                                ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  key: const Key('home-games-promo-action'),
                                  onPressed: onOpenGames,
                                  icon: const Icon(
                                    Icons.sports_esports_rounded,
                                  ),
                                  label: const Text('LIHAT GAME'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(
                                      double.infinity,
                                      50,
                                    ),
                                    backgroundColor: AppColors.kaiBlue,
                                    foregroundColor: AppColors.white,
                                    shape: const StadiumBorder(),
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
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PostJourneyCard extends StatelessWidget {
  const _PostJourneyCard({
    required this.inspirationSaved,
    required this.onRewards,
    required this.onSaveInspiration,
  });

  final bool inspirationSaved;
  final VoidCallback onRewards;
  final VoidCallback onSaveInspiration;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('home-post-journey-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFDDE5FA)),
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
                  color: AppColors.goldSurface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFA66D00),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cerita perjalanan selesai',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Yogyakarta Explorer · Free Meal Voucher tersedia',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            bandungJourneyIdea.title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: AppColors.navy),
          ),
          Text(
            bandungJourneyIdea.description,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onRewards,
                  child: const Text('Lihat reward'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('save-bandung-inspiration'),
                  onPressed: inspirationSaved ? null : onSaveInspiration,
                  icon: Icon(
                    inspirationSaved
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(
                    inspirationSaved ? 'Tersimpan' : 'Simpan Bandung',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Rekomendasi lokal · jadwal dan harga tidak ditampilkan.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF7B86A0),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.customerName});

  final String customerName;

  @override
  Widget build(BuildContext context) {
    // The web reference has no system status bar, while Android devices can
    // reserve a sizeable top inset for a notch or camera cutout. SafeArea
    // moves the greeting below that inset, so the header must grow by the
    // same amount; otherwise the fixed Pay-card overlap covers the name.
    final topSystemInset = MediaQuery.viewPaddingOf(context).top;

    return SizedBox(
      key: const Key('home-header'),
      height: 190 + topSystemInset,
      child: ClipPath(
        clipper: const _HeaderWaveClipper(),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.header),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: -46,
                bottom: 10,
                child: Image.asset(
                  'assets/images/home/home_header_scene.webp',
                  fit: BoxFit.cover,
                  alignment: const Alignment(.06, .2),
                  filterQuality: FilterQuality.high,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0x884225D2),
                      Color(0x22593DE0),
                      Color(0x555A26C7),
                    ],
                    stops: [0, .55, 1],
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 14, 18, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good Morning,',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: AppColors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x330B075A),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                              ),
                              Text(
                                customerName,
                                style: Theme.of(context).textTheme.displayMedium
                                    ?.copyWith(
                                      color: AppColors.white,
                                      fontSize: 38,
                                      height: 1.03,
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x440B075A),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _HeaderCircleButton(
                        icon: Icons.shopping_cart_outlined,
                        label: 'Cart',
                        onTap: () => _showPrototypeMessage(
                          context,
                          'Cart is outside this prototype.',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _HeaderCircleButton(
                        icon: Icons.mail_outline_rounded,
                        label: 'Messages',
                        onTap: () => _showPrototypeMessage(
                          context,
                          'No new journey messages.',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _LanguageChip(
                        onTap: () => _showPrototypeMessage(
                          context,
                          'English is selected for this demo.',
                        ),
                      ),
                    ],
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

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: const Color(0x1FFFFFFF),
        shape: const CircleBorder(side: BorderSide(color: Color(0x33FFFFFF))),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: AppColors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x1FFFFFFF),
      borderRadius: AppRadii.chip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.chip,
        child: const SizedBox(
          height: 42,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇺🇸', style: TextStyle(fontSize: 16)),
                SizedBox(width: 5),
                Text(
                  'EN',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayCard extends StatelessWidget {
  const _PayCard({required this.railPoints, required this.level});

  final int railPoints;
  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('home-pay-card'),
      height: 160,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        boxShadow: AppShadows.softCard,
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: InkWell(
                    borderRadius: AppRadii.compactCard,
                    onTap: () =>
                        _showPrototypeMessage(context, 'KAI Pay balance: Rp0.'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              const _WalletMark(),
                              const SizedBox(width: 6),
                              Text(
                                'Pay',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: AppColors.navy),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Text(
                                'Rp0',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(color: AppColors.navy),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.kaiBlue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(indent: 8, endIndent: 8),
                Expanded(
                  flex: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      Expanded(
                        child: _PayAction(
                          icon: Icons.qr_code_scanner_rounded,
                          label: 'Scan',
                        ),
                      ),
                      Expanded(
                        child: _PayAction(
                          icon: Icons.add_card_rounded,
                          label: 'Top Up',
                        ),
                      ),
                      Expanded(
                        child: _PayAction(
                          icon: Icons.history_rounded,
                          label: 'History',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SizedBox(
            height: 51,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const _GoldCoin(size: 28),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: _formatNumber(railPoints),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: const Color(0xFFB98100),
                                      ),
                                ),
                                TextSpan(
                                  text: ' Poin Rail',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => context.go(AppRoutes.jelajahExploreLocation),
                  borderRadius: AppRadii.chip,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 9,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.goldSurface,
                      borderRadius: AppRadii.chip,
                    ),
                    child: Row(
                      children: [
                        const _GoldCoin(size: 22),
                        const SizedBox(width: 6),
                        Text(
                          'Explorer Lv.$level',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: const Color(0xFF9A6B00)),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: Color(0xFF9A6B00),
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
    );
  }
}

class _WalletMark extends StatelessWidget {
  const _WalletMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 28,
      decoration: BoxDecoration(
        gradient: AppGradients.primaryButton,
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Icon(
        Icons.account_balance_wallet_rounded,
        color: Colors.white,
        size: 19,
      ),
    );
  }
}

class _PayAction extends StatelessWidget {
  const _PayAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.compactCard,
      onTap: () =>
          _showPrototypeMessage(context, '$label is ready for the demo.'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.kaiBlue, size: 27),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceRail extends StatelessWidget {
  const _ServiceRail();

  static const services = [
    ('Intercity', AppColors.indigo),
    ('Local', AppColors.orange),
    ('Commuter', AppColors.redOrange),
    ('LRT', AppColors.pink),
    ('Airport', AppColors.skyBlue),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: services.map((service) {
        return Expanded(
          child: InkWell(
            borderRadius: AppRadii.compactCard,
            onTap: () => _showPrototypeMessage(
              context,
              '${service.$1} schedules are outside this demo.',
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: service.$2,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: service.$2.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      service.$1 == 'Airport'
                          ? Icons.flight_rounded
                          : Icons.train_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    child: Text(
                      service.$1,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NextJourneyCard extends StatelessWidget {
  const _NextJourneyCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return _HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'NEXT JOURNEY',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF7890C8),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const StatusPill(
                label: 'Tepat waktu',
                icon: Icons.check_circle,
                tone: StatusPillTone.success,
              ),
            ],
          ),
          Text(
            'Jakarta → Yogyakarta',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.navy,
              fontSize: 23,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '09:00 · Today · Taksaka 84',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: const Color(0xFF7890C8)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.train_rounded),
            label: const Text('Open Live Journey'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.kaiBlue,
              side: const BorderSide(color: AppColors.kaiBlue),
              minimumSize: const Size(0, 40),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplorationCard extends StatelessWidget {
  const _ExplorationCard({
    required this.distanceKm,
    required this.progress,
    required this.onTap,
  });

  final int distanceKm;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5F7FF),
      borderRadius: AppRadii.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your exploration story',
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: AppColors.navy),
                    ),
                  ),
                  const _MiniBadge(
                    color: AppColors.kaiBlue,
                    icon: Icons.train_rounded,
                  ),
                  const SizedBox(width: 6),
                  const _MiniBadge(
                    color: AppColors.royalPurple,
                    icon: Icons.map_rounded,
                  ),
                  const SizedBox(width: 6),
                  const _MiniBadge(
                    color: Color(0xFFD8DDEA),
                    icon: Icons.lock_rounded,
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF9AB0E5)),
                ],
              ),
              Text(
                '$distanceKm / 500 KM',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.navy,
                  fontSize: 30,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                value: '${(progress * 100).round()} percent',
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(500 - distanceKm).clamp(0, 500)} KM to your next milestone',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF7890C8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x223A60D6),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: 19, color: AppColors.white),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onToday});

  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.restaurant_outlined,
        'RailFood',
        () => _showPrototypeMessage(
          context,
          'RailFood demo tersedia melalui Station Guide di Live Journey.',
        ),
      ),
      (
        Icons.train_rounded,
        'Stations',
        () => _showPrototypeMessage(
          context,
          'Station directory is outside this demo.',
        ),
      ),
      (Icons.today_rounded, 'Aktivitas\nHari Ini', onToday),
      (
        Icons.grid_view_rounded,
        'Show more',
        () => _showPrototypeMessage(
          context,
          'More services are outside this demo.',
        ),
      ),
    ];

    return Row(
      children: actions.map((action) {
        return Expanded(
          child: InkWell(
            onTap: action.$3,
            borderRadius: AppRadii.compactCard,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.softBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(action.$1, color: AppColors.kaiBlue, size: 27),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    action.$2,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.navy,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _JelajahBanner extends StatelessWidget {
  const _JelajahBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.compactCard,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        height: 110,
        decoration: const BoxDecoration(gradient: AppGradients.promotional),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/home/jelajah_promo_train.webp',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xE83828D8),
                        Color(0xB53F2BD5),
                        Color(0x004D35CD),
                      ],
                      stops: [0, .45, .76],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Jelajah Nusantara',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.white,
                                  fontSize: 19,
                                ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: AppRadii.chip,
                          ),
                          child: const Text(
                            'New ✦',
                            style: TextStyle(
                              color: AppColors.magenta,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Every journey becomes\npart of your story.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.white,
                        fontSize: 13,
                        height: 1.2,
                        shadows: const [
                          Shadow(color: Color(0x550E075B), blurRadius: 7),
                        ],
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

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFE5EBFA)),
        boxShadow: AppShadows.softCard,
      ),
      child: child,
    );
  }
}

class _GoldCoin extends StatelessWidget {
  const _GoldCoin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFFFC336),
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x55C58B00), blurRadius: 5)],
      ),
      child: Icon(Icons.star_rounded, size: size * 0.6, color: AppColors.white),
    );
  }
}

class _HeaderWaveClipper extends CustomClipper<Path> {
  const _HeaderWaveClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 18)
      ..quadraticBezierTo(
        size.width * .22,
        size.height + 3,
        size.width * .5,
        size.height - 4,
      )
      ..quadraticBezierTo(
        size.width * .78,
        size.height - 12,
        size.width,
        size.height - 20,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _HeaderWaveClipper oldClipper) => false;
}

void _showPrototypeMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _formatNumber(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
