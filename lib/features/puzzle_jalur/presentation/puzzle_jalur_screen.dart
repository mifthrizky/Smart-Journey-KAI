import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../shared/state/demo_state.dart';
import '../domain/puzzle_board.dart';

enum _RailRushView { dashboard, game }

enum _GamePhase { ready, playing, running, success, failed }

enum _TutorialStep { rotate, connectors, complete }

class PuzzleJalurScreen extends ConsumerStatefulWidget {
  const PuzzleJalurScreen({super.key});

  @override
  ConsumerState<PuzzleJalurScreen> createState() => _PuzzleJalurScreenState();
}

class _PuzzleJalurScreenState extends ConsumerState<PuzzleJalurScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final _audio = _RailRushAudio();
  final _focusNode = FocusNode(debugLabel: 'Rail Rush keyboard');
  late final AnimationController _timerController;
  late final AnimationController _trainController;
  late final AnimationController _shakeController;
  late RailRushBoardState _board;
  _RailRushView _view = _RailRushView.dashboard;
  _GamePhase _phase = _GamePhase.ready;
  int _levelId = 1;
  bool _daily = false;
  int? _hintIndex;
  int _hintTurns = 0;
  Set<int> _broken = {};
  List<int>? _route;
  late RailRushRouteAnalysis _analysis;
  _TutorialStep _tutorialStep = _TutorialStep.complete;
  int _keyboardIndex = 0;

  double get _remaining => 60 * (1 - _timerController.value);
  bool get _isInteractive =>
      _phase == _GamePhase.ready || _phase == _GamePhase.playing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _board = RailRushBoardState.seeded(railRushLevels.first, 1);
    _analysis = analyzeRoute(_board.tiles);
    _timerController =
        AnimationController(vsync: this, duration: const Duration(seconds: 60))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed &&
                _phase == _GamePhase.playing) {
              _failLevel();
            }
          });
    _trainController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1300),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed &&
              _phase == _GamePhase.running) {
            _finishLevel();
          }
        });
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_phase == _GamePhase.playing) _timerController.forward();
      if (_phase == _GamePhase.running) _trainController.forward();
      if (_view == _RailRushView.game &&
          ref.read(demoControllerProvider).railRushEffectsEnabled) {
        unawaited(_audio.resumeAmbience());
      }
    } else {
      _timerController.stop();
      _trainController.stop();
      unawaited(_audio.pause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerController.dispose();
    _trainController.dispose();
    _shakeController.dispose();
    _focusNode.dispose();
    unawaited(_audio.dispose());
    super.dispose();
  }

  int _seedFor(int levelId, bool daily) {
    if (daily) return hashSeed('${dailySeedUtc()}|rail-rush');
    final attempt =
        ref.read(demoControllerProvider).railRushAttempts[levelId] ?? 0;
    return hashSeed('campaign|$levelId|$attempt');
  }

  void _openLevel(int levelId, {bool daily = false}) {
    final effectiveLevel = daily ? 3 : levelId.clamp(1, 5);
    _timerController.reset();
    _trainController.reset();
    _shakeController.reset();
    setState(() {
      _levelId = effectiveLevel;
      _daily = daily;
      _board = RailRushBoardState.seeded(
        railRushLevels[effectiveLevel - 1],
        _seedFor(effectiveLevel, daily),
      );
      _view = _RailRushView.game;
      _phase = _GamePhase.ready;
      _hintIndex = null;
      _hintTurns = 0;
      _broken = {};
      _analysis = analyzeRoute(_board.tiles);
      _route = _analysis.finalPath;
      _tutorialStep =
          !_daily &&
              effectiveLevel == 1 &&
              !ref.read(demoControllerProvider).railRushTutorialSeen
          ? _TutorialStep.rotate
          : _TutorialStep.complete;
      _keyboardIndex = 0;
    });
    _audio.setEnabled(ref.read(demoControllerProvider).railRushEffectsEnabled);
  }

  void _ensureStarted() {
    if (_phase != _GamePhase.ready || _tutorialStep != _TutorialStep.complete) {
      return;
    }
    setState(() => _phase = _GamePhase.playing);
    _timerController.forward();
    unawaited(_audio.startAmbience());
  }

  void _rotate(int index) {
    if (!_isInteractive || index < 0 || index >= 16) return;
    if (_board.tiles[index].isEmpty) {
      _invalidFeedback({index});
      return;
    }
    final tutorialTarget = _tutorialTarget;
    if (_tutorialStep == _TutorialStep.rotate && index != tutorialTarget) {
      _invalidFeedback({index});
      return;
    }
    if (_tutorialStep == _TutorialStep.complete) _ensureStarted();
    setState(() {
      _board.rotate(index);
      _hintIndex = null;
      _hintTurns = 0;
      _broken = {};
      _analysis = analyzeRoute(_board.tiles);
      _route = _analysis.finalPath;
      _keyboardIndex = index;
      if (_tutorialStep == _TutorialStep.rotate &&
          _board.tiles[index].isCorrect) {
        _tutorialStep = _TutorialStep.connectors;
      }
    });
    unawaited(_audio.cue('rotate.wav'));
    if (_board.combo >= 2) HapticFeedback.selectionClick();
  }

  void _showHint() {
    if (!_isInteractive ||
        !_board.canUseHint ||
        _tutorialStep != _TutorialStep.complete) {
      return;
    }
    _ensureStarted();
    final hint = _board.useHint();
    setState(() {
      _hintIndex = hint;
      _hintTurns = hint == null ? 0 : _board.clockwiseTurnsToSolution(hint);
      _broken = {};
    });
    unawaited(_audio.cue('hint.wav'));
    HapticFeedback.selectionClick();
  }

  void _runTrain() {
    if (!_isInteractive || _tutorialStep != _TutorialStep.complete) return;
    _ensureStarted();
    final path = _board.validate();
    if (path == null) {
      _invalidFeedback(_board.brokenTiles());
      return;
    }
    _timerController.stop();
    setState(() {
      _route = path;
      _broken = {};
      _hintIndex = null;
      _phase = _GamePhase.running;
    });
    unawaited(_audio.cue('train.wav'));
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _trainController.value = 1;
      _finishLevel();
    } else {
      _trainController.forward(from: 0);
    }
  }

  int? get _tutorialTarget {
    if (_tutorialStep != _TutorialStep.rotate) return null;
    for (final index in _board.level.path) {
      if (!_board.tiles[index].isCorrect) return index;
    }
    return null;
  }

  void _completeTutorial() {
    if (_tutorialStep != _TutorialStep.connectors) return;
    ref.read(demoControllerProvider.notifier).markRailRushTutorialSeen();
    setState(() => _tutorialStep = _TutorialStep.complete);
  }

  void _invalidFeedback(Set<int> broken) {
    setState(() {
      _broken = broken;
      _hintIndex = null;
    });
    _shakeController.forward(from: 0);
    unawaited(_audio.cue('invalid.wav'));
    HapticFeedback.lightImpact();
  }

  void _retry() {
    if (!_daily) {
      ref
          .read(demoControllerProvider.notifier)
          .advanceRailRushAttempt(_levelId);
    }
    _openLevel(_levelId, daily: _daily);
  }

  Future<void> _failLevel() async {
    if (!mounted || _phase == _GamePhase.failed) return;
    _timerController.stop();
    setState(() => _phase = _GamePhase.failed);
    unawaited(_audio.cue('invalid.wav'));
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _FailureDialog(
        onRetry: () {
          Navigator.of(dialogContext).pop();
          _retry();
        },
        onDashboard: () {
          Navigator.of(dialogContext).pop();
          _showDashboard();
        },
      ),
    );
  }

  Future<void> _finishLevel() async {
    if (!mounted || _phase == _GamePhase.success) return;
    final result = calculatePerformance(
      moves: _board.moves,
      minimumMoves: _board.minimumMoves,
      remainingSeconds: _remaining,
      maxCombo: _board.maxCombo,
      hintsUsed: _board.hintsUsed,
    );
    ref
        .read(demoControllerProvider.notifier)
        .recordRailRushLevel(
          levelId: _levelId,
          stars: result.stars,
          moves: _board.moves,
          score: result.score,
          hintsUsed: _board.hintsUsed,
          isDaily: _daily,
          dateUtc: _daily ? dailySeedUtc() : null,
        );
    final bestMoves =
        ref.read(demoControllerProvider).railRushBestMoves[_levelId] ??
        _board.moves;
    setState(() => _phase = _GamePhase.success);
    unawaited(_audio.cue('success.wav'));
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _SuccessDialog(
        level: _board.level,
        result: result,
        moves: _board.moves,
        bestMoves: bestMoves,
        remaining: _remaining,
        combo: _board.maxCombo,
        daily: _daily,
        badgeUnlocked: !_daily && _levelId == 5,
        onReplay: () {
          Navigator.of(dialogContext).pop();
          _retry();
        },
        onContinue: () {
          Navigator.of(dialogContext).pop();
          if (_daily) {
            _showDashboard();
          } else if (_levelId < 5) {
            _openLevel(_levelId + 1);
          } else {
            _showDashboard();
          }
        },
      ),
    );
  }

  void _showDashboard() {
    _timerController.stop();
    _trainController.stop();
    unawaited(_audio.pause());
    setState(() {
      _view = _RailRushView.dashboard;
      _phase = _GamePhase.ready;
    });
  }

  void _back() {
    if (_view == _RailRushView.game) {
      _showDashboard();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.jelajahExploreLocation);
    }
  }

  void _toggleEffects() {
    final enabled = !ref.read(demoControllerProvider).railRushEffectsEnabled;
    ref
        .read(demoControllerProvider.notifier)
        .setRailRushEffectsEnabled(enabled);
    _audio.setEnabled(enabled);
    if (!enabled) unawaited(_audio.pause());
    setState(() {});
  }

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _back();
      return KeyEventResult.handled;
    }
    if (_view != _RailRushView.game) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.keyH) {
      _showHint();
    } else if (event.logicalKey == LogicalKeyboardKey.keyR) {
      _retry();
    } else if (event.logicalKey == LogicalKeyboardKey.keyE) {
      _toggleEffects();
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      _rotate(_keyboardIndex);
    } else {
      final row = _keyboardIndex ~/ 4;
      final column = _keyboardIndex % 4;
      var next = _keyboardIndex;
      if (event.logicalKey == LogicalKeyboardKey.arrowUp && row > 0) {
        next -= 4;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowDown && row < 3) {
        next += 4;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft && column > 0) {
        next--;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight && column < 3) {
        next++;
      }
      if (next == _keyboardIndex) return KeyEventResult.ignored;
      setState(() => _keyboardIndex = next);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);
    return PopScope(
      canPop: _view == _RailRushView.dashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF220C5E),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF351183), Color(0xFF220C5E)],
            ),
          ),
          child: SafeArea(
            child: Focus(
              focusNode: _focusNode,
              autofocus: true,
              onKeyEvent: _handleKey,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: _view == _RailRushView.dashboard
                    ? _RailRushDashboard(
                        key: const ValueKey('rail-rush-dashboard'),
                        state: state,
                        onBack: _back,
                        onContinue: () => _openLevel(
                          state.railRushLastLevel.clamp(
                            1,
                            state.railRushHighestUnlockedLevel,
                          ),
                        ),
                        onOpenLevel: (level) => _openLevel(level),
                        onDaily: () => _openLevel(3, daily: true),
                        onEffects: _toggleEffects,
                      )
                    : _buildGame(state),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGame(DemoState state) => LayoutBuilder(
    key: const ValueKey('rail-rush-game'),
    builder: (context, constraints) {
      final compact = constraints.maxHeight < 820;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, compact ? 2 : 6, 16, 8),
            child: Column(
              children: [
                _GameToolbar(
                  level: _board.level,
                  completed: state.railRushStationStampIds.length,
                  daily: _daily,
                  effects: state.railRushEffectsEnabled,
                  onBack: _back,
                  onEffects: _toggleEffects,
                  onMission: () => _showMission(state),
                ),
                SizedBox(height: compact ? 5 : 8),
                if (_tutorialStep == _TutorialStep.complete)
                  _ObjectiveBanner(
                    solved: _route != null,
                    broken: _broken.isNotEmpty,
                  )
                else
                  _TutorialCoachCard(
                    step: _tutorialStep,
                    onContinue: _completeTutorial,
                  ),
                SizedBox(height: compact ? 5 : 7),
                _RushTimer(controller: _timerController),
                SizedBox(height: compact ? 5 : 7),
                _JourneyScene(
                  city: _board.level.city,
                  sceneAsset: _board.level.sceneAsset,
                  progress: _timerController,
                  forceComplete:
                      _phase == _GamePhase.running ||
                      _phase == _GamePhase.success,
                  compact: compact,
                ),
                SizedBox(height: compact ? 5 : 8),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _shakeController,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _RotationBoard(
                          board: _board,
                          hintIndex: _hintIndex,
                          hintTurns: _hintTurns,
                          tutorialIndex: _tutorialTarget,
                          broken: _broken,
                          route: _route,
                          analysis: _analysis,
                          keyboardIndex: _keyboardIndex,
                          trainProgress: _trainController,
                          onTap: _rotate,
                        ),
                      ),
                    ),
                    builder: (context, child) {
                      final shake =
                          math.sin(_shakeController.value * math.pi * 6) *
                          (1 - _shakeController.value) *
                          5;
                      return Transform.translate(
                        offset: Offset(shake, 0),
                        child: child,
                      );
                    },
                  ),
                ),
                SizedBox(height: compact ? 6 : 8),
                _StatsRow(
                  moves: _board.moves,
                  hintsLeft: 3 - _board.hintsUsed,
                  minimumMoves: _board.minimumMoves,
                  maxCombo: _board.maxCombo,
                  hintsUsed: _board.hintsUsed,
                  timer: _timerController,
                  onHint: _showHint,
                ),
                SizedBox(height: compact ? 6 : 8),
                SizedBox(
                  width: double.infinity,
                  height: compact ? 48 : 52,
                  child: FilledButton.icon(
                    key: const Key('rail-rush-run-button'),
                    onPressed: _isInteractive ? _runTrain : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3B6FF0),
                      disabledBackgroundColor: const Color(0xFF28395F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      _phase == _GamePhase.running
                          ? 'KERETA BERJALAN'
                          : _route == null
                          ? 'PERIKSA JALUR'
                          : 'JALANKAN KERETA',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                SizedBox(height: compact ? 3 : 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_daily ? 'DAILY' : 'CAMPAIGN'} · ${_tutorialStep != _TutorialStep.complete
                            ? 'TUTORIAL AKTIF'
                            : _phase == _GamePhase.ready
                            ? 'PUTAR UBIN UNTUK MULAI'
                            : 'RUSH DIMULAI'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFAAA4D3),
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('rail-rush-retry-button'),
                      onPressed: _isInteractive ? _retry : null,
                      child: const Text(
                        'ULANGI',
                        style: TextStyle(fontSize: 9, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Future<void> _showMission(DemoState state) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _MissionSheet(
      state: state,
      onDaily: () {
        Navigator.of(context).pop();
        _openLevel(3, daily: true);
      },
    ),
  );
}

class _RailRushDashboard extends StatelessWidget {
  const _RailRushDashboard({
    super.key,
    required this.state,
    required this.onBack,
    required this.onContinue,
    required this.onOpenLevel,
    required this.onDaily,
    required this.onEffects,
  });
  final DemoState state;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final ValueChanged<int> onOpenLevel;
  final VoidCallback onDaily;
  final VoidCallback onEffects;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430),
      child: CustomScrollView(
        key: const Key('rail-rush-dashboard-scroll'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      color: Colors.white,
                      tooltip: 'Kembali ke Jelajah',
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    const Expanded(
                      child: Text(
                        'Rail Rush',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onEffects,
                      color: Colors.white,
                      tooltip: 'Efek',
                      icon: Icon(
                        state.railRushEffectsEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _DashboardHero(state: state),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    key: const Key('rail-rush-start-button'),
                    onPressed: onContinue,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3B6FF0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      state.railRushStationStampIds.isEmpty
                          ? 'MULAI PERJALANAN'
                          : 'LANJUTKAN PERJALANAN',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const _HowToPlayCard(),
                const SizedBox(height: 18),
                const Text(
                  'RUTE CAMPAIGN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .7,
                  ),
                ),
                const SizedBox(height: 10),
                ...railRushLevels.map((level) {
                  final unlocked =
                      level.id <= state.railRushHighestUnlockedLevel;
                  final completed = state.railRushStationStampIds.contains(
                    level.id,
                  );
                  return _CheckpointCard(
                    level: level,
                    unlocked: unlocked,
                    completed: completed,
                    stars: state.railRushBestStars[level.id] ?? 0,
                    score: state.railRushBestScores[level.id] ?? 0,
                    onTap: unlocked ? () => onOpenLevel(level.id) : null,
                  );
                }),
                const SizedBox(height: 10),
                _RetentionCard(state: state, onDaily: onDaily),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({required this.state});
  final DemoState state;
  @override
  Widget build(BuildContext context) {
    final scene =
        railRushLevels[state.railRushLastLevel.clamp(1, railRushLevels.length) -
                1]
            .sceneAsset;
    return Container(
      height: 178,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        image: DecorationImage(
          image: AssetImage(scene),
          fit: BoxFit.cover,
          opacity: .34,
        ),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2A50), Color(0xFF21104F)],
        ),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JAKARTA  →  YOGYAKARTA',
                style: TextStyle(
                  color: Color(0xFFAFC7FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Putar rel.\nKalahkan waktu.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  _HeroChip(
                    icon: Icons.star_rounded,
                    label:
                        '${state.railRushBestStars.values.fold<int>(0, (a, b) => a + b)}/15',
                  ),
                  const SizedBox(width: 8),
                  _HeroChip(
                    icon: Icons.speed_rounded,
                    label:
                        'Best ${state.railRushBestScores.values.fold<int>(0, math.max)}',
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: state.railRushBadgeUnlocked
                ? const _RailPathfinderBadge(size: 72)
                : const SizedBox(width: 104, child: _MiniTrain()),
          ),
        ],
      ),
    );
  }
}

class _HowToPlayCard extends StatelessWidget {
  const _HowToPlayCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
    decoration: BoxDecoration(
      color: const Color(0x14FFFFFF),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x24FFFFFF)),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CARA BERMAIN',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: .7,
          ),
        ),
        SizedBox(height: 9),
        _HowToStep(number: '1', text: 'Putar ubin rel 90°.'),
        _HowToStep(
          number: '2',
          text: 'Cocokkan ujung rel dari START ke STASIUN.',
        ),
        _HowToStep(
          number: '3',
          text: 'Jalankan kereta setelah seluruh jalur siap.',
          last: true,
        ),
      ],
    ),
  );
}

class _HowToStep extends StatelessWidget {
  const _HowToStep({
    required this.number,
    required this.text,
    this.last = false,
  });

  final String number;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 7),
    child: Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF4D70EF),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFD8D5F0),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0x331D51B7),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: const Color(0x337FB5FF)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFFFFD257)),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _CheckpointCard extends StatelessWidget {
  const _CheckpointCard({
    required this.level,
    required this.unlocked,
    required this.completed,
    required this.stars,
    required this.score,
    required this.onTap,
  });
  final RailRushLevel level;
  final bool unlocked;
  final bool completed;
  final int stars;
  final int score;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: unlocked ? const Color(0x1FFFFFFF) : const Color(0x0FFFFFFF),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completed
                      ? const Color(0xFFF2BF48)
                      : unlocked
                      ? const Color(0xFF4D70EF)
                      : const Color(0xFF45327C),
                ),
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : unlocked
                      ? Icons.train_rounded
                      : Icons.lock_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEVEL 0${level.id} · ${level.city.toUpperCase()}',
                      style: TextStyle(
                        color: unlocked
                            ? Colors.white
                            : const Color(0xFF8D83B2),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      completed
                          ? '$score skor terbaik'
                          : unlocked
                          ? 'Siap dimainkan'
                          : 'Selesaikan level sebelumnya',
                      style: const TextStyle(
                        color: Color(0xFFAAA4D3),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  3,
                  (i) => Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: i < stars
                        ? const Color(0xFFFFD257)
                        : const Color(0xFF66558E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RetentionCard extends StatelessWidget {
  const _RetentionCard({required this.state, required this.onDaily});
  final DemoState state;
  final VoidCallback onDaily;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0x1AFFFFFF),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x24FFFFFF)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'MISI HARIAN',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              '🔥 ${state.railRushDailyStreak} hari',
              style: const TextStyle(
                color: Color(0xFFFFD257),
                fontWeight: FontWeight.w800,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'Selesaikan 3 level tanpa petunjuk · ${state.railRushCleanWinLevelIds.length.clamp(0, 3)}/3',
          style: const TextStyle(color: Color(0xFFC8C2E5), fontSize: 10),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('rail-rush-daily-button'),
          onPressed: onDaily,
          icon: const Icon(Icons.today_rounded, size: 17),
          label: Text(
            state.railRushLastDailyDate == dailySeedUtc()
                ? 'MAIN LAGI DAILY RAIL'
                : 'MAINKAN DAILY RAIL',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Color(0x557FA4FF)),
          ),
        ),
      ],
    ),
  );
}

class _GameToolbar extends StatelessWidget {
  const _GameToolbar({
    required this.level,
    required this.completed,
    required this.daily,
    required this.effects,
    required this.onBack,
    required this.onEffects,
    required this.onMission,
  });
  final RailRushLevel level;
  final int completed;
  final bool daily;
  final bool effects;
  final VoidCallback onBack;
  final VoidCallback onEffects;
  final VoidCallback onMission;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 42,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 370;
        return Row(
          children: [
            IconButton(
              onPressed: onBack,
              color: Colors.white,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 38, height: 40),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
            ),
            const Icon(Icons.train_rounded, color: Colors.white, size: 25),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Rail Rush',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (compact)
              IconButton(
                onPressed: onMission,
                tooltip: 'Misi',
                color: Colors.white,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 36,
                ),
                icon: const Icon(Icons.flag_rounded, size: 17),
              )
            else
              _TinyButton(label: 'MISI', onTap: onMission),
            const SizedBox(width: 5),
            if (compact)
              IconButton(
                onPressed: onEffects,
                tooltip: effects ? 'Matikan efek' : 'Nyalakan efek',
                color: Colors.white,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 36,
                ),
                icon: Icon(
                  effects ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  size: 17,
                ),
              )
            else
              _TinyButton(
                label: effects ? 'EFEK · ON' : 'EFEK · OFF',
                onTap: onEffects,
              ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF5B3FE0),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                daily ? 'DAILY' : 'LEVEL 0${level.id} · $completed/5',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _TinyButton extends StatelessWidget {
  const _TinyButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(7),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x66241868),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _TutorialCoachCard extends StatelessWidget {
  const _TutorialCoachCard({required this.step, required this.onContinue});

  final _TutorialStep step;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final connectorStep = step == _TutorialStep.connectors;
    return Container(
      key: const Key('rail-rush-tutorial'),
      constraints: const BoxConstraints(minHeight: 42),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEEE9FF),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFBBA9FF)),
      ),
      child: Row(
        children: [
          Icon(
            connectorStep
                ? Icons.alt_route_rounded
                : Icons.rotate_right_rounded,
            color: const Color(0xFF48249C),
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              connectorStep
                  ? 'Ujung biru tersambung. Hindari ujung merah, lalu sambungkan START ke STASIUN.'
                  : 'Putar ubin yang disorot sampai arah relnya cocok.',
              style: const TextStyle(
                color: Color(0xFF251060),
                fontSize: 9.5,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (connectorStep)
            TextButton(
              key: const Key('rail-rush-tutorial-continue'),
              onPressed: onContinue,
              child: const Text('MENGERTI'),
            ),
        ],
      ),
    );
  }
}

class _ObjectiveBanner extends StatelessWidget {
  const _ObjectiveBanner({required this.solved, required this.broken});
  final bool solved;
  final bool broken;
  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: solved ? const Color(0xFFE8F8EE) : const Color(0xFFF1EEFF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(
          solved
              ? Icons.check_circle_rounded
              : broken
              ? Icons.warning_rounded
              : Icons.adjust_rounded,
          color: solved
              ? const Color(0xFF218754)
              : broken
              ? const Color(0xFFE85B4B)
              : const Color(0xFF3B6FF0),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            solved
                ? 'Jalur siap — jalankan kereta'
                : broken
                ? 'Rel masih terputus, periksa ubin bergetar'
                : 'Putar ubin, lalu sambungkan jalur',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF2A1A7A),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RushTimer extends StatelessWidget {
  const _RushTimer({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final remaining = 60 * (1 - controller.value);
      final danger = remaining <= 10;
      return Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: remaining / 60,
                minHeight: 8,
                backgroundColor: const Color(0x33FFFFFF),
                valueColor: AlwaysStoppedAnimation(
                  danger ? const Color(0xFFFF5D69) : const Color(0xFF6ED9FF),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              remaining.toStringAsFixed(1),
              style: TextStyle(
                color: danger
                    ? const Color(0xFFFFBDC2)
                    : const Color(0xFFDCE6FF),
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _JourneyScene extends StatelessWidget {
  const _JourneyScene({
    required this.city,
    required this.sceneAsset,
    required this.progress,
    required this.forceComplete,
    required this.compact,
  });
  final String city;
  final String sceneAsset;
  final AnimationController progress;
  final bool forceComplete;
  final bool compact;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: compact ? 70 : 82,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Image.asset(
              sceneAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              cacheWidth: 1536,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xAA2D1478), Color(0x33472394)],
              ),
            ),
          ),
          const Positioned(
            left: 10,
            top: 7,
            child: _SceneChip(label: 'START', blue: true),
          ),
          Positioned(
            right: 10,
            top: 7,
            child: _SceneChip(label: city.toUpperCase()),
          ),
          Positioned(
            left: 18,
            right: 72,
            bottom: 15,
            child: Container(height: 2, color: const Color(0x88B9B0F8)),
          ),
          AnimatedBuilder(
            animation: progress,
            child: const SizedBox(width: 58, child: _MiniTrain()),
            builder: (context, child) {
              final value = forceComplete ? 1.0 : progress.value;
              return Align(
                alignment: Alignment(-.82 + value.clamp(0, 1) * 1.62, .78),
                child: child,
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _SceneChip extends StatelessWidget {
  const _SceneChip({required this.label, this.blue = false});
  final String label;
  final bool blue;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: blue ? const Color(0xFF4877FF) : const Color(0xFF302078),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 7,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _MiniTrain extends StatelessWidget {
  const _MiniTrain();
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2,
    child: Image.asset(
      'assets/images/games/puzzle_jalur/v2/rail_rush_locomotive.webp',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      cacheWidth: 384,
    ),
  );
}

class _RotationBoard extends StatelessWidget {
  const _RotationBoard({
    required this.board,
    required this.hintIndex,
    required this.hintTurns,
    required this.tutorialIndex,
    required this.broken,
    required this.route,
    required this.analysis,
    required this.keyboardIndex,
    required this.trainProgress,
    required this.onTap,
  });
  final RailRushBoardState board;
  final int? hintIndex;
  final int hintTurns;
  final int? tutorialIndex;
  final Set<int> broken;
  final List<int>? route;
  final RailRushRouteAnalysis analysis;
  final int keyboardIndex;
  final AnimationController trainProgress;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 7.0;
      const pad = 14.0;
      final tileSize = (constraints.maxWidth - pad * 2 - gap * 3) / 4;
      Offset position(int index) => Offset(
        pad + (index % 4) * (tileSize + gap),
        pad + (index ~/ 4) * (tileSize + gap),
      );
      final routeSet = route?.toSet() ?? const <int>{};
      return Container(
        decoration: BoxDecoration(
          color: const Color(0x1A160747),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -7,
              top: position(0).dy + tileSize / 2 - 12,
              child: const _EdgeMarker(
                icon: Icons.home_rounded,
                color: Color(0xFF4877FF),
              ),
            ),
            Positioned(
              right: -7,
              top: position(15).dy + tileSize / 2 - 12,
              child: const _EdgeMarker(
                icon: Icons.location_on_rounded,
                color: Color(0xFFF47A32),
              ),
            ),
            for (var index = 0; index < 16; index++)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 180),
                left: position(index).dx,
                top: position(index).dy,
                width: tileSize,
                height: tileSize,
                child: RepaintBoundary(
                  child: _RailTile(
                    key: Key('rail-rush-tile-$index'),
                    tile: board.tiles[index],
                    hinted: hintIndex == index,
                    hintTurns: hintIndex == index ? hintTurns : 0,
                    tutorialTarget: tutorialIndex == index,
                    broken: broken.contains(index),
                    active: routeSet.contains(index),
                    reachable: analysis.reachableTiles.contains(index),
                    brokenDirections: {
                      for (final edge in analysis.brokenEdges)
                        if (edge.tileIndex == index) edge.direction,
                    },
                    selected: keyboardIndex == index,
                    onTap: () => onTap(index),
                  ),
                ),
              ),
            if (route != null && route!.isNotEmpty)
              _BoardTrain(
                points: route!
                    .map(
                      (index) =>
                          position(index) + Offset(tileSize / 2, tileSize / 2),
                    )
                    .toList(growable: false),
                progress: trainProgress,
                tileSize: tileSize,
              ),
          ],
        ),
      );
    },
  );
}

class _EdgeMarker extends StatelessWidget {
  const _EdgeMarker({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
    child: Icon(icon, color: Colors.white, size: 13),
  );
}

class _RailTile extends StatelessWidget {
  const _RailTile({
    super.key,
    required this.tile,
    required this.hinted,
    required this.hintTurns,
    required this.tutorialTarget,
    required this.broken,
    required this.active,
    required this.reachable,
    required this.brokenDirections,
    required this.selected,
    required this.onTap,
  });
  final RailRushTile tile;
  final bool hinted;
  final int hintTurns;
  final bool tutorialTarget;
  final bool broken;
  final bool active;
  final bool reachable;
  final Set<TrackDirection> brokenDirections;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    if (tile.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x221C0B53),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0x22FFFFFF)),
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Putar ubin rel 90 derajat',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            boxShadow: hinted
                ? const [BoxShadow(color: Color(0xAAFFD257), blurRadius: 12)]
                : tutorialTarget
                ? const [BoxShadow(color: Color(0xCCFFD257), blurRadius: 15)]
                : active
                ? const [BoxShadow(color: Color(0xAA6FF4FF), blurRadius: 11)]
                : null,
            border: Border.all(
              color: broken
                  ? const Color(0xFFFF6B72)
                  : selected
                  ? Colors.white
                  : const Color(0x55FFFFFF),
              width: selected ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _RailTilePainter(
                    tile: tile,
                    active: active,
                    reachable: reachable,
                    brokenDirections: brokenDirections,
                  ),
                ),
                if (hinted || tutorialTarget)
                  Positioned(
                    right: 5,
                    top: 5,
                    child: Container(
                      key: hinted ? const Key('rail-rush-hint-guidance') : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9C94A),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.rotate_right_rounded,
                            size: 12,
                            color: Color(0xFF3A236D),
                          ),
                          if (hinted)
                            Text(
                              ' $hintTurns×',
                              style: const TextStyle(
                                color: Color(0xFF3A236D),
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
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
      ),
    );
  }
}

class _RailTilePainter extends CustomPainter {
  const _RailTilePainter({
    required this.tile,
    required this.active,
    required this.reachable,
    required this.brokenDirections,
  });
  final RailRushTile tile;
  final bool active;
  final bool reachable;
  final Set<TrackDirection> brokenDirections;
  static const palettes = [
    [Color(0xFF9CAEF0), Color(0xFF6680DC), Color(0xFF302A72)],
    [Color(0xFFD0B4ED), Color(0xFFA47BD0), Color(0xFF432568)],
    [Color(0xFFF1D58D), Color(0xFFDDAE51), Color(0xFF76521D)],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final colors = palettes[tile.palette % palettes.length];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors.take(2).toList(),
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(tile.rotation * math.pi / 2);
    canvas.translate(-size.width / 2, -size.height / 2);
    final path = tile.shape == RailRushTrackShape.straight
        ? (Path()
            ..moveTo(0, size.height / 2)
            ..lineTo(size.width, size.height / 2))
        : (Path()
            ..moveTo(0, size.height / 2)
            ..quadraticBezierTo(
              size.width / 2,
              size.height / 2,
              size.width / 2,
              size.height,
            ));
    if (active) {
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0x886FF4FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * .38
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = colors[2].withValues(alpha: .62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .34
        ..strokeCap = StrokeCap.butt,
    );
    _drawSleepers(canvas, path, size, colors[2]);
    canvas.drawPath(
      path,
      Paint()
        ..color = active ? const Color(0xFFD4F8FF) : const Color(0xFFE4E7F3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .19
        ..strokeCap = StrokeCap.butt,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = active ? const Color(0xFF2877D9) : colors[2]
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .105
        ..strokeCap = StrokeCap.butt,
    );
    canvas.restore();
    _drawConnectors(canvas, size);
  }

  void _drawSleepers(Canvas canvas, Path path, Size size, Color color) {
    final metrics = path.computeMetrics().toList(growable: false);
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final spacing = size.width / 7.2;
    final sleeper = Paint()
      ..color = color.withValues(alpha: .95)
      ..strokeWidth = math.max(2, size.width * .042)
      ..strokeCap = StrokeCap.round;
    for (
      double offset = spacing * .45;
      offset < metric.length;
      offset += spacing
    ) {
      final tangent = metric.getTangentForOffset(offset);
      if (tangent == null) continue;
      final normal = Offset(-math.sin(tangent.angle), math.cos(tangent.angle));
      final half = size.width * .17;
      canvas.drawLine(
        tangent.position - normal * half,
        tangent.position + normal * half,
        sleeper,
      );
    }
  }

  void _drawConnectors(Canvas canvas, Size size) {
    for (final direction in TrackDirection.values) {
      if (tile.connections & direction.bit == 0) continue;
      final center = switch (direction) {
        TrackDirection.north => Offset(size.width / 2, 4),
        TrackDirection.east => Offset(size.width - 4, size.height / 2),
        TrackDirection.south => Offset(size.width / 2, size.height - 4),
        TrackDirection.west => Offset(4, size.height / 2),
      };
      final broken = brokenDirections.contains(direction);
      final color = broken
          ? const Color(0xFFFF5D69)
          : reachable
          ? const Color(0xFF2F74F2)
          : const Color(0xFFEEEAF9);
      canvas.drawCircle(
        center,
        size.width * .068,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(center, size.width * .045, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _RailTilePainter oldDelegate) =>
      oldDelegate.tile != tile ||
      oldDelegate.active != active ||
      oldDelegate.reachable != reachable ||
      oldDelegate.brokenDirections.length != brokenDirections.length ||
      !oldDelegate.brokenDirections.containsAll(brokenDirections);
}

class _BoardTrain extends StatefulWidget {
  const _BoardTrain({
    required this.points,
    required this.progress,
    required this.tileSize,
  });
  final List<Offset> points;
  final AnimationController progress;
  final double tileSize;

  @override
  State<_BoardTrain> createState() => _BoardTrainState();
}

class _BoardTrainState extends State<_BoardTrain> {
  late PathMetric _metric;

  @override
  void initState() {
    super.initState();
    _rebuildMetric();
  }

  @override
  void didUpdateWidget(covariant _BoardTrain oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tileSize != widget.tileSize ||
        !listEquals(oldWidget.points, widget.points)) {
      _rebuildMetric();
    }
  }

  void _rebuildMetric() {
    final points = widget.points;
    final track = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final midpoint = Offset.lerp(points[i], points[i + 1], .5)!;
      track.quadraticBezierTo(
        points[i].dx,
        points[i].dy,
        midpoint.dx,
        midpoint.dy,
      );
    }
    track.lineTo(points.last.dx, points.last.dy);
    _metric = track.computeMetrics().first;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.progress,
    child: const SizedBox(width: 38, child: _MiniTrain()),
    builder: (context, child) {
      final tangent = _metric.getTangentForOffset(
        _metric.length * widget.progress.value.clamp(0, 1),
      )!;
      return Positioned(
        left: tangent.position.dx - 19,
        top: tangent.position.dy - 12,
        child: Transform.rotate(angle: tangent.angle, child: child),
      );
    },
  );
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.moves,
    required this.hintsLeft,
    required this.minimumMoves,
    required this.maxCombo,
    required this.hintsUsed,
    required this.timer,
    required this.onHint,
  });
  final int moves;
  final int hintsLeft;
  final int minimumMoves;
  final int maxCombo;
  final int hintsUsed;
  final AnimationController timer;
  final VoidCallback onHint;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.refresh_rounded,
            label: 'LANGKAH',
            value: '$moves',
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: _StatCard(
            key: const Key('rail-rush-hint-button'),
            icon: Icons.lightbulb_outline_rounded,
            label: 'PETUNJUK',
            value: '$hintsLeft',
            onTap: onHint,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: AnimatedBuilder(
            animation: timer,
            builder: (context, _) {
              final points = calculatePerformance(
                moves: math.max(moves, minimumMoves),
                minimumMoves: minimumMoves,
                remainingSeconds: 60 * (1 - timer.value),
                maxCombo: maxCombo,
                hintsUsed: hintsUsed,
              ).points;
              return _StatCard(
                icon: Icons.confirmation_num_rounded,
                label: 'SKOR LEVEL',
                value: '+$points',
                gold: true,
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.gold = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool gold;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x1FFFFFFF),
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: gold ? const Color(0xFFFFD557) : Colors.white,
              size: 20,
            ),
            const SizedBox(width: 4),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: gold ? const Color(0xFFFFD557) : Colors.white,
                    fontSize: 6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: gold ? const Color(0xFFFFD557) : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SuccessDialog extends StatelessWidget {
  const _SuccessDialog({
    required this.level,
    required this.result,
    required this.moves,
    required this.bestMoves,
    required this.remaining,
    required this.combo,
    required this.daily,
    required this.badgeUnlocked,
    required this.onReplay,
    required this.onContinue,
  });
  final RailRushLevel level;
  final RailRushPerformance result;
  final int moves;
  final int bestMoves;
  final double remaining;
  final int combo;
  final bool daily;
  final bool badgeUnlocked;
  final VoidCallback onReplay;
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24),
    child: Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6846CD), Color(0xFF230F69)],
        ),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeUnlocked)
            const _RailPathfinderBadge(size: 82)
          else
            _CityStamp(level: level),
          const SizedBox(height: 8),
          Text(
            daily ? 'Daily Rail selesai' : 'Tiba di ${level.city}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => Icon(
                Icons.star_rounded,
                size: 37,
                color: i < result.stars
                    ? const Color(0xFFFFD257)
                    : const Color(0xFF6F5A9C),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Cap ${level.city} tersimpan · Best $bestMoves langkah',
            style: const TextStyle(
              color: Color(0xFFD6D2EF),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '+${result.points}',
            style: const TextStyle(
              color: Color(0xFFFFD257),
              fontSize: 29,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'SKOR LEVEL',
            style: TextStyle(color: Color(0xFFD6D2EF), fontSize: 8),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ResultMetric(value: '$moves', label: 'LANGKAH'),
              _ResultMetric(value: '${remaining.ceil()}s', label: 'SISA WAKTU'),
              _ResultMetric(value: '×$combo', label: 'MAX COMBO'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3B6FF0),
              ),
              child: Text(
                daily
                    ? 'KEMBALI KE CAMPAIGN'
                    : level.id < 5
                    ? 'LEVEL BERIKUTNYA'
                    : 'LIHAT BADGE',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          TextButton(
            onPressed: onReplay,
            child: const Text(
              'Main lagi',
              style: TextStyle(color: Color(0xFFDCD8F2)),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CityStamp extends StatelessWidget {
  const _CityStamp({required this.level});

  final RailRushLevel level;

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFFFFD257),
      boxShadow: const [BoxShadow(color: Color(0x66FFD257), blurRadius: 16)],
      border: Border.all(color: const Color(0xFFFFEEAE), width: 2),
    ),
    child: ClipOval(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(level.sceneAsset, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(color: Color(0x55301982)),
          ),
          const Icon(Icons.check_rounded, color: Colors.white, size: 34),
        ],
      ),
    ),
  );
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Color(0xFFD5D0EE), fontSize: 6),
          ),
        ],
      ),
    ),
  );
}

class _FailureDialog extends StatelessWidget {
  const _FailureDialog({required this.onRetry, required this.onDashboard});
  final VoidCallback onRetry;
  final VoidCallback onDashboard;
  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: const Color(0xFF31147D),
    icon: const Icon(
      Icons.timer_off_rounded,
      color: Color(0xFFFFD257),
      size: 50,
    ),
    title: const Text(
      'Waktu habis',
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
    ),
    content: const Text(
      'Kereta tiba sebelum jalur selesai. Putar ulang rel dan coba lagi.',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFFD6D2EF)),
    ),
    actionsAlignment: MainAxisAlignment.center,
    actions: [
      TextButton(onPressed: onDashboard, child: const Text('Dashboard')),
      FilledButton(onPressed: onRetry, child: const Text('COBA LAGI')),
    ],
  );
}

class _MissionSheet extends StatelessWidget {
  const _MissionSheet({required this.state, required this.onDaily});
  final DemoState state;
  final VoidCallback onDaily;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF31147D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x55FFFFFF),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Misi perjalanan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _MissionTile(
            title: 'Tanpa petunjuk',
            trailing: '${state.railRushCleanWinLevelIds.length.clamp(0, 3)}/3',
            subtitle: 'Selesaikan 3 level berbeda tanpa memakai petunjuk.',
          ),
          _MissionTile(
            title: 'Daily Rail',
            trailing: '🔥 ${state.railRushDailyStreak} hari',
            subtitle: state.railRushLastDailyDate == dailySeedUtc()
                ? 'Daily Rail hari ini sudah selesai.'
                : 'Puzzle yang sama untuk semua pemain hari ini.',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onDaily,
              child: const Text('MAINKAN LEVEL HARIAN'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({
    required this.title,
    required this.trailing,
    required this.subtitle,
  });
  final String title;
  final String trailing;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0x18FFFFFF),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFFD6D2EF), fontSize: 10),
              ),
            ],
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            color: Color(0xFFFFD257),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _RailPathfinderBadge extends StatelessWidget {
  const _RailPathfinderBadge({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFFFFF0A1), Color(0xFFD69122), Color(0xFF7E4313)],
          ),
          border: Border.all(color: const Color(0xFFFFE889), width: 4),
          boxShadow: const [
            BoxShadow(color: Color(0x66FFCF4A), blurRadius: 17),
          ],
        ),
        child: Icon(
          Icons.train_rounded,
          color: const Color(0xFF2B126E),
          size: size * .48,
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'RAIL PATHFINDER',
        style: TextStyle(
          color: Color(0xFFFFE078),
          fontSize: 7,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _RailRushAudio {
  static const _root = 'audio/games/puzzle_jalur/';
  final AudioPlayer _ambience = AudioPlayer(playerId: 'rail-rush-ambience');
  final AudioPlayer _effect = AudioPlayer(playerId: 'rail-rush-effects');
  Future<AudioPool>? _rotatePool;
  bool _started = false;
  bool _enabled = true;

  void setEnabled(bool value) => _enabled = value;
  Future<void> startAmbience() async {
    if (!_enabled) return;
    try {
      if (!_started) {
        _started = true;
        await _ambience.setReleaseMode(ReleaseMode.loop);
        await _ambience.setVolume(.2);
        await _ambience.play(AssetSource('${_root}puzzle_ambience.mp3'));
      } else {
        await _ambience.resume();
      }
    } catch (_) {}
  }

  Future<void> resumeAmbience() => startAmbience();
  Future<void> cue(String name) async {
    if (!_enabled) return;
    if (name == 'rotate.wav') {
      try {
        final pool = await (_rotatePool ??= AudioPool.createFromAsset(
          path: '${_root}rotate.wav',
          minPlayers: 2,
          maxPlayers: 3,
        ));
        await pool.start(volume: .6);
        return;
      } catch (_) {
        // Keep the single-player fallback for unsupported platforms.
      }
    }
    try {
      await _effect.stop();
      await _effect.play(AssetSource('$_root$name'), volume: .6);
    } catch (_) {}
  }

  Future<void> pause() async {
    try {
      await _ambience.pause();
      await _effect.pause();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _ambience.dispose();
    await _effect.dispose();
    final rotatePool = _rotatePool;
    if (rotatePool != null) {
      try {
        await (await rotatePool).dispose();
      } catch (_) {}
    }
  }
}
