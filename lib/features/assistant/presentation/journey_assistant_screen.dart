import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../data/mock/mock_assistant.dart';
import '../../../data/models/assistant_message.dart';
import '../../../data/models/daily_engagement.dart';
import '../../../data/models/smart_journey.dart';
import '../../../shared/state/demo_state.dart';

class JourneyAssistantScreen extends ConsumerStatefulWidget {
  const JourneyAssistantScreen({
    this.entryContext = AssistantEntryContext.home,
    super.key,
  });

  final AssistantEntryContext entryContext;

  @override
  ConsumerState<JourneyAssistantScreen> createState() =>
      _JourneyAssistantScreenState();
}

class _JourneyAssistantScreenState
    extends ConsumerState<JourneyAssistantScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<Timer> _introTimers = [];
  late final DemoController _demoController;
  Timer? _replyTimer;
  String? _selectedTrain;
  String? _pendingReplyId;
  String? _pendingPrompt;
  int _introStage = 0;
  bool _introStarted = false;

  @override
  void initState() {
    super.initState();
    _demoController = ref.read(demoControllerProvider.notifier);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introStarted) return;
    _introStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _playIntro());
  }

  @override
  void deactivate() {
    _replyTimer?.cancel();
    final id = _pendingReplyId;
    final prompt = _pendingPrompt;
    _pendingReplyId = null;
    _pendingPrompt = null;
    if (id != null && prompt != null) {
      // Deactivation happens while the element tree is being rebuilt. Defer the
      // provider update until that frame has finished to avoid dirtying an
      // ancestor during build, while still resolving the local typing state.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _demoController.completeAssistantReply(messageId: id, prompt: prompt);
      });
    }
    super.deactivate();
  }

  @override
  void dispose() {
    _cancelIntro();
    _replyTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _playIntro() {
    _cancelIntro();
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _introStage = 5);
      return;
    }
    setState(() => _introStage = 1);
    _introTimers
      ..add(Timer(const Duration(milliseconds: 360), () => _setIntroStage(2)))
      ..add(Timer(const Duration(milliseconds: 720), () => _setIntroStage(3)))
      ..add(Timer(const Duration(milliseconds: 1420), () => _setIntroStage(4)))
      ..add(Timer(const Duration(milliseconds: 1760), () => _setIntroStage(5)));
  }

  void _setIntroStage(int stage) {
    if (!mounted) return;
    setState(() => _introStage = stage);
    _scrollToBottom();
  }

  void _cancelIntro() {
    for (final timer in _introTimers) {
      timer.cancel();
    }
    _introTimers.clear();
  }

  void _goBack() {
    _finishPendingReply();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homePath);
    }
  }

  void _sendMessage([String? suggestedPrompt]) {
    if (_pendingReplyId != null) return;
    final prompt = (suggestedPrompt ?? _messageController.text).trim();
    if (prompt.isEmpty) return;

    final pendingId = _demoController.submitAssistantPrompt(prompt);
    if (pendingId == null) return;

    _messageController.clear();
    setState(() {
      _pendingReplyId = pendingId;
      _pendingPrompt = prompt;
      _introStage = 5;
    });
    _scrollToBottom();

    if (MediaQuery.disableAnimationsOf(context)) {
      _finishPendingReply();
      return;
    }
    final delay = Duration(
      milliseconds: (700 + prompt.length * 8).clamp(700, 1200),
    );
    _replyTimer = Timer(delay, _finishPendingReply);
  }

  void _finishPendingReply({bool rebuild = true}) {
    _replyTimer?.cancel();
    final id = _pendingReplyId;
    final prompt = _pendingPrompt;
    if (id == null || prompt == null) return;
    _demoController.completeAssistantReply(messageId: id, prompt: prompt);
    _pendingReplyId = null;
    _pendingPrompt = null;
    if (rebuild && mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  void _resetConversation() {
    _replyTimer?.cancel();
    _pendingReplyId = null;
    _pendingPrompt = null;
    _demoController.resetAssistantConversation();
    _playIntro();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(
      demoControllerProvider.select((state) => state.assistantMessages),
    );
    final preferences = ref.watch(
      demoControllerProvider.select((state) => state.smartJourneyPreferences),
    );
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      color: const Color(0xFFF6F8FC),
      child: Column(
        children: [
          _AssistantHeader(
            onBack: _goBack,
            onReplay: _playIntro,
            onReset: _resetConversation,
            onAboutData: _showDataSheet,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SmartJourneyContext(preferences: preferences),
                  const SizedBox(height: 14),
                  if (_introStage >= 1)
                    _Reveal(
                      reducedMotion: reducedMotion,
                      child: _MessageBubble(message: messages[0]),
                    ),
                  if (_introStage >= 2)
                    _Reveal(
                      reducedMotion: reducedMotion,
                      child: _MessageBubble(message: messages[1]),
                    ),
                  if (_introStage == 3)
                    _Reveal(
                      reducedMotion: reducedMotion,
                      child: const _TypingBubble(key: Key('intro-typing')),
                    ),
                  if (_introStage >= 4)
                    _Reveal(
                      reducedMotion: reducedMotion,
                      child: _MessageBubble(message: messages[2]),
                    ),
                  if (_introStage >= 5) ...[
                    _Reveal(
                      reducedMotion: reducedMotion,
                      child: _RecommendationCard(
                        selectedTrain: _selectedTrain,
                        onSelected: (trainName) {
                          _demoController.recordAssistantRecommendationViewed();
                          setState(() => _selectedTrain = trainName);
                          _showMessage(
                            '$trainName dipilih sebagai data contoh.',
                          );
                        },
                        onCheckSchedule: () {
                          _demoController.recordAssistantRecommendationViewed();
                          _showDataSheet();
                        },
                      ),
                    ),
                    for (final message in messages.skip(3))
                      _MessageBubble(message: message),
                  ],
                ],
              ),
            ),
          ),
          _MessageComposer(
            entryContext: widget.entryContext,
            controller: _messageController,
            enabled: _pendingReplyId == null,
            onSend: _sendMessage,
            onSuggestion: _sendMessage,
            onMicrophone: () => _showMessage(
              'Input suara disimulasikan pada prototype frontend ini.',
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showDataSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _DataInfoSheet(),
    );
  }
}

class _SmartJourneyContext extends StatelessWidget {
  const _SmartJourneyContext({required this.preferences});

  final SmartJourneyPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('assistant-smart-journey-context'),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF3FF),
        borderRadius: AppRadii.compactCard,
        border: Border.all(color: const Color(0xFFD8E3FF)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 20,
            color: AppColors.kaiBlue,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Smart Journey · ${preferences.activeLabels.join(' · ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistantHeader extends StatelessWidget {
  const _AssistantHeader({
    required this.onBack,
    required this.onReplay,
    required this.onReset,
    required this.onAboutData,
  });

  final VoidCallback onBack;
  final VoidCallback onReplay;
  final VoidCallback onReset;
  final VoidCallback onAboutData;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: const BoxDecoration(
        color: Color(0xFF173B73),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _RailLinePainter()),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 8, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    tooltip: 'Kembali',
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Journey Assistant',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: AppColors.white,
                                fontSize: 22,
                                letterSpacing: -.4,
                              ),
                        ),
                        const SizedBox(height: 5),
                        const Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0xFF70D39A),
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox(width: 7, height: 7),
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Loko · siap membantu',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xD9FFFFFF),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_AssistantMenuAction>(
                    tooltip: 'Opsi lainnya',
                    color: AppColors.white,
                    iconColor: AppColors.white,
                    onSelected: (action) {
                      switch (action) {
                        case _AssistantMenuAction.replay:
                          onReplay();
                        case _AssistantMenuAction.reset:
                          onReset();
                        case _AssistantMenuAction.about:
                          onAboutData();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _AssistantMenuAction.replay,
                        child: Text('Putar ulang intro'),
                      ),
                      PopupMenuItem(
                        value: _AssistantMenuAction.reset,
                        child: Text('Hapus percakapan'),
                      ),
                      PopupMenuItem(
                        value: _AssistantMenuAction.about,
                        child: Text('Tentang data demo'),
                      ),
                    ],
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

enum _AssistantMenuAction { replay, reset, about }

class _RailLinePainter extends CustomPainter {
  const _RailLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x16FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final upper = Path()
      ..moveTo(size.width * .52, size.height)
      ..quadraticBezierTo(
        size.width * .73,
        size.height * .46,
        size.width,
        size.height * .58,
      );
    final lower = Path()
      ..moveTo(size.width * .46, size.height)
      ..quadraticBezierTo(
        size.width * .69,
        size.height * .62,
        size.width,
        size.height * .74,
      );
    canvas
      ..drawPath(upper, paint)
      ..drawPath(lower, paint);
  }

  @override
  bool shouldRepaint(covariant _RailLinePainter oldDelegate) => false;
}

class _Reveal extends StatelessWidget {
  const _Reveal({required this.child, required this.reducedMotion});

  final Widget child;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.status == AssistantMessageStatus.typing) {
      return const _TypingBubble(key: Key('assistant-typing'));
    }
    final fromAssistant = message.author == AssistantAuthor.assistant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: fromAssistant
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: [
          if (fromAssistant) ...[
            const _AssistantAvatar(),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: fromAssistant
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  constraints: const BoxConstraints(maxWidth: 310),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: fromAssistant ? AppColors.white : AppColors.kaiBlue,
                    border: fromAssistant
                        ? Border.all(color: const Color(0xFFE5EAF3))
                        : null,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(fromAssistant ? 5 : 18),
                      bottomRight: Radius.circular(fromAssistant ? 18 : 5),
                    ),
                    boxShadow: fromAssistant
                        ? const [
                            BoxShadow(
                              color: Color(0x0F173B73),
                              blurRadius: 14,
                              offset: Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    message.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: fromAssistant ? AppColors.navy : AppColors.white,
                      height: 1.42,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.timeLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF8793AA),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (fromAssistant) const SizedBox(width: 30),
        ],
      ),
    );
  }
}

class _AssistantAvatar extends StatelessWidget {
  const _AssistantAvatar();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loko, asisten perjalanan',
      image: true,
      child: Container(
        width: 50,
        height: 50,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE7FA)),
        ),
        child: Transform.scale(
          scale: 1.04,
          alignment: Alignment.topCenter,
          child: Image.asset(
            'assets/images/assistant/loko_companion_v2.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AssistantAvatar(),
          const SizedBox(width: 10),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(5),
              ),
              border: Border.all(color: const Color(0xFFE5EAF3)),
            ),
            child: const _TypingDots(),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          final phase = (_controller.value - index * .16) % 1;
          final lift = phase < .5 ? phase * 2 : (1 - phase) * 2;
          return Transform.translate(
            offset: Offset(0, -2.5 * lift),
            child: Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                color: Color.lerp(
                  const Color(0xFF9AA7BB),
                  AppColors.kaiBlue,
                  lift,
                ),
                shape: BoxShape.circle,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.selectedTrain,
    required this.onSelected,
    required this.onCheckSchedule,
  });

  final String? selectedTrain;
  final ValueChanged<String> onSelected;
  final VoidCallback onCheckSchedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(60, 0, 0, 18),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: const Color(0xFFE4EAF4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10173B73),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            key: const Key('assistant-demo-data-label'),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2DF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Data contoh · bukan jadwal langsung',
              style: TextStyle(
                color: Color(0xFF9A5A17),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 7),
          for (
            var index = 0;
            index < MockAssistant.recommendations.length;
            index++
          ) ...[
            _TrainRow(
              recommendation: MockAssistant.recommendations[index],
              selected:
                  selectedTrain == MockAssistant.recommendations[index].name,
              onTap: () =>
                  onSelected(MockAssistant.recommendations[index].name),
            ),
            if (index < MockAssistant.recommendations.length - 1)
              const Divider(height: 1, color: Color(0xFFE8EDF5)),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCheckSchedule,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Cek jadwal aktual'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.kaiBlue,
                side: const BorderSide(color: Color(0xFFADC1F5)),
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainRow extends StatelessWidget {
  const _TrainRow({
    required this.recommendation,
    required this.selected,
    required this.onTap,
  });

  final TrainRecommendation recommendation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF0F4FF) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(recommendation.accent).withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.train_rounded,
                  color: Color(recommendation.accent),
                  size: 24,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      recommendation.route,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF63718B),
                      ),
                    ),
                    Text(
                      recommendation.schedule,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF8793AA),
                      ),
                    ),
                    Text(
                      'Mulai Rp ${_formatRupiah(recommendation.priceRupiah)}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.kaiBlue,
                        fontWeight: FontWeight.w800,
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

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.entryContext,
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.onSuggestion,
    required this.onMicrophone,
  });

  final AssistantEntryContext entryContext;
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;
  final ValueChanged<String> onSuggestion;
  final VoidCallback onMicrophone;

  @override
  Widget build(BuildContext context) {
    final suggestions = switch (entryContext) {
      AssistantEntryContext.home => const {
        'Cek jadwal': 'Ada jadwal ke Yogyakarta?',
        'Rekomendasi': 'Apa rekomendasi perjalanan untukku?',
        'RailFood': 'Bagaimana cara pesan makan?',
      },
      AssistantEntryContext.tickets => const {
        'Fasilitas': 'Apa fasilitas di Taksaka 84?',
        'Reminder': 'Bagaimana mengatur pengingat tiba?',
        'E-ticket': 'Bagaimana melihat e-ticket saya?',
      },
      AssistantEntryContext.liveJourney => const {
        'Info stasiun': 'Bagaimana cek informasi stasiun Purwokerto?',
        'Pesan makan': 'Bagaimana cara pesan makan?',
        'Waktu tiba': 'Bagaimana memastikan waktu tiba?',
      },
      AssistantEntryContext.jelajah => const {
        'Misi hari ini': 'Apa misi Jelajah hari ini?',
        'Poin Rail': 'Bagaimana cara mendapatkan Poin Rail?',
        'Badge': 'Bagaimana cara membuka badge Jelajah?',
      },
    };
    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        color: const Color(0xFFF6F8FC),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 7),
                itemBuilder: (_, index) {
                  final suggestion = suggestions.entries.elementAt(index);
                  return ActionChip(
                    onPressed: enabled
                        ? () => onSuggestion(suggestion.value)
                        : null,
                    label: Text(suggestion.key),
                    avatar: Icon(switch (index) {
                      0 => Icons.schedule_rounded,
                      1 => Icons.restaurant_rounded,
                      _ => Icons.location_on_outlined,
                    }, size: 16),
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: Color(0xFFDDE5F1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelStyle: const TextStyle(
                      color: Color(0xFF38537D),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                  );
                },
              ),
            ),
            const SizedBox(height: 7),
            TextField(
              controller: controller,
              enabled: enabled,
              onSubmitted: (_) => onSend(),
              textInputAction: TextInputAction.send,
              decoration: InputDecoration(
                hintText: enabled
                    ? 'Tanya Loko apa saja...'
                    : 'Loko sedang mengetik...',
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.fromLTRB(17, 10, 5, 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: const BorderSide(color: Color(0xFFDDE5F1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: const BorderSide(
                    color: AppColors.kaiBlue,
                    width: 1.5,
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: const BorderSide(color: Color(0xFFE5EAF2)),
                ),
                suffixIconConstraints: const BoxConstraints(minWidth: 88),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: enabled ? onMicrophone : null,
                      tooltip: 'Input suara simulasi',
                      icon: const Icon(Icons.mic_none_rounded),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: IconButton.filled(
                        onPressed: enabled ? onSend : null,
                        tooltip: 'Kirim pesan',
                        icon: const Icon(Icons.send_rounded, size: 19),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.kaiBlue,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: const Color(0xFFB9C5D8),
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
    );
  }
}

class _DataInfoSheet extends StatelessWidget {
  const _DataInfoSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.verified_outlined,
              color: AppColors.kaiBlue,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              'Tentang data perjalanan',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: 8),
            Text(
              'Jadwal dan harga pada kartu adalah data contoh untuk prototype. '
              'Gunakan Access by KAI untuk jadwal, tarif, kursi, peron, '
              'Trip Planner, Railfood, dan Live Tracking yang aktual.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.5),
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
}

String _formatRupiah(int value) {
  final digits = value.toString();
  final output = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) output.write('.');
    output.write(digits[i]);
  }
  return output.toString();
}
