import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/state/demo_state.dart';
import '../../../shared/widgets/rail_loading_indicator.dart';
import '../domain/rail_adventure_catalog.dart';
import '../domain/train_runner_world.dart';
import 'train_runner_game.dart';

class TrainRunnerScreen extends ConsumerStatefulWidget {
  const TrainRunnerScreen({super.key});

  @override
  ConsumerState<TrainRunnerScreen> createState() => _TrainRunnerScreenState();
}

class _TrainRunnerScreenState extends ConsumerState<TrainRunnerScreen>
    with WidgetsBindingObserver {
  late final TrainRunnerGame _game;
  late final _RunnerAudio _audio;
  final ValueNotifier<RunnerSnapshot> _snapshotNotifier = ValueNotifier(
    const RunnerSnapshot(
      score: 0,
      tickets: 0,
      successfulDucks: 0,
      obstaclesBroken: 0,
      canBoost: true,
      isBoosting: false,
      boostRemaining: 0,
      boostCooldown: 0,
      isDucking: false,
      tutorialStep: RunnerTutorialStep.jump,
      status: RunnerStatus.running,
      theme: RailAdventureTheme.jakarta,
      themeTransition: 1,
      cityLabelVisible: false,
    ),
  );
  RunnerSnapshot get _snapshot => _snapshotNotifier.value;
  bool _showLobby = true;
  late String _previewSkinId;
  bool _paused = false;
  bool _gameOver = false;
  bool _muted = false;
  final FocusNode _keyboardFocus = FocusNode(debugLabel: 'Train Runner input');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audio = _RunnerAudio();
    final selectedSkin = ref.read(
      demoControllerProvider.select(
        (state) => state.selectedRailAdventureSkinId,
      ),
    );
    _previewSkinId = selectedSkin;
    _game = TrainRunnerGame(
      onSnapshot: _onSnapshot,
      onCue: _onCue,
      onGameOver: _onGameOver,
      selectedSkinId: selectedSkin,
      runnerWorld: TrainRunnerWorld()..pause(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keyboardFocus.requestFocus();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.reducedMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keyboardFocus.dispose();
    _snapshotNotifier.dispose();
    unawaited(_audio.dispose());
    super.dispose();
  }

  void _onSnapshot(RunnerSnapshot snapshot) {
    if (!mounted) return;
    _snapshotNotifier.value = snapshot;
    if (!_showLobby) _claimCompletedMissions(snapshot);
  }

  void _claimCompletedMissions(RunnerSnapshot snapshot) {
    final controller = ref.read(demoControllerProvider.notifier);
    for (final mission in railAdventureMissions) {
      if (!mission.isCompleted(
        score: snapshot.score,
        coins: snapshot.tickets,
        successfulDucks: snapshot.successfulDucks,
        obstaclesBroken: snapshot.obstaclesBroken,
      )) {
        continue;
      }
      if (!controller.completeRailAdventureMission(mission.id)) continue;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '${mission.title} selesai · +${mission.rewardCoins} coin',
              ),
            ),
          );
      });
    }
  }

  void _onCue(RunnerCue cue) {
    unawaited(_audio.playCue(cue));
  }

  void _onGameOver() {
    if (!mounted) return;
    ref
        .read(demoControllerProvider.notifier)
        .recordTrainRunnerRun(
          score: _game.runnerWorld.score,
          tickets: _game.runnerWorld.tickets,
        );
    setState(() => _gameOver = true);
    unawaited(_audio.pauseMusic());
  }

  Future<void> _activateAudio() => _audio.ensureMusicPlaying();

  void _jump() {
    if (_showLobby) return;
    unawaited(_activateAudio());
    _game.jump();
  }

  void _pressDown() {
    if (_showLobby) return;
    unawaited(_activateAudio());
    _game.pressDown();
  }

  void _releaseDown() => _game.releaseDown();

  void _boost() {
    if (_showLobby) return;
    unawaited(_activateAudio());
    _game.boost();
  }

  void _pause() {
    if (_showLobby || _gameOver || _paused) return;
    _game.pauseGame();
    setState(() => _paused = true);
    unawaited(_audio.pauseMusic());
  }

  void _resume() {
    _game.resumeGame();
    setState(() => _paused = false);
    unawaited(_audio.resumeMusic());
  }

  void _restart() {
    _game.restartGame();
    setState(() {
      _gameOver = false;
      _paused = false;
    });
    unawaited(_audio.ensureMusicPlaying());
  }

  void _startJourney() {
    final selected = ref
        .read(demoControllerProvider)
        .selectedRailAdventureSkinId;
    if (_game.selectedSkinId == selected) {
      _beginJourney();
      return;
    }
    unawaited(_prepareSkinAndStart(selected));
  }

  Future<void> _prepareSkinAndStart(String selected) async {
    await _game.setSelectedSkin(selected);
    if (!mounted) return;
    _beginJourney();
  }

  void _beginJourney() {
    _game.restartGame();
    setState(() {
      _showLobby = false;
      _gameOver = false;
      _paused = false;
    });
    unawaited(_audio.ensureMusicPlaying());
    _keyboardFocus.requestFocus();
  }

  void _openLobby() {
    _game.pauseGame();
    unawaited(_audio.pauseMusic());
    setState(() {
      _previewSkinId = ref
          .read(demoControllerProvider)
          .selectedRailAdventureSkinId;
      _showLobby = true;
      _paused = false;
      _gameOver = false;
    });
  }

  void _selectSkin(String id) {
    ref.read(demoControllerProvider.notifier).selectRailAdventureSkin(id);
    unawaited(_game.setSelectedSkin(id));
  }

  void _previewSkin(String id) => setState(() => _previewSkinId = id);

  void _equipPreviewSkin() {
    _selectSkin(_previewSkinId);
    setState(() {});
  }

  void _buyPreviewSkin() {
    final skin = railAdventureSkinById(_previewSkinId);
    final result = ref
        .read(demoControllerProvider.notifier)
        .purchaseRailAdventureSkin(skin.id);
    final message = switch (result) {
      RailAdventurePurchaseResult.purchased => '${skin.name} berhasil dibeli',
      RailAdventurePurchaseResult.alreadyOwned => '${skin.name} sudah dimiliki',
      RailAdventurePurchaseResult.notEnoughKilometers =>
        'Butuh ${skin.distanceRequirementKm} KM Jelajah untuk membuka pembelian',
      RailAdventurePurchaseResult.notEnoughCoins =>
        'Coin belum cukup. Harga skin ${skin.coinPrice} coin',
      RailAdventurePurchaseResult.unknownSkin => 'Skin tidak ditemukan',
    };
    if (result == RailAdventurePurchaseResult.purchased ||
        result == RailAdventurePurchaseResult.alreadyOwned) {
      unawaited(_game.setSelectedSkin(skin.id));
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    unawaited(
      _audio.setMuted(_muted, resumeWhenEnabled: !_paused && !_gameOver),
    );
  }

  void _goBack() {
    _game.pauseGame();
    unawaited(_audio.pauseMusic());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.jelajahExploreLocation);
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _releaseDown();
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _jump();
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _pressDown();
    } else if (event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.keyB) {
      _boost();
    } else if (event.logicalKey == LogicalKeyboardKey.keyP ||
        event.logicalKey == LogicalKeyboardKey.escape) {
      _paused ? _resume() : _pause();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(demoControllerProvider);
    final activeMission = nextRailAdventureMission(
      state.completedRailAdventureMissionIds,
    );
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _game.pauseGame();
          unawaited(_audio.pauseMusic());
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF2A1070),
        body: Focus(
          focusNode: _keyboardFocus,
          autofocus: true,
          onKeyEvent: _handleKey,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 820;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Column(
                      children: [
                        ValueListenableBuilder<RunnerSnapshot>(
                          valueListenable: _snapshotNotifier,
                          builder: (context, snapshot, _) => _RunnerToolbar(
                            city: snapshot.theme.city,
                            onBack: _goBack,
                            onPause: _pause,
                          ),
                        ),
                        ValueListenableBuilder<RunnerSnapshot>(
                          valueListenable: _snapshotNotifier,
                          builder: (context, snapshot, _) =>
                              _ScoreHud(snapshot: snapshot, compact: compact),
                        ),
                        const SizedBox(height: 6),
                        ValueListenableBuilder<RunnerSnapshot>(
                          valueListenable: _snapshotNotifier,
                          builder: (context, snapshot, _) =>
                              _RunnerMissionStrip(
                                snapshot: snapshot,
                                mission: activeMission,
                                completedCount: state
                                    .completedRailAdventureMissionIds
                                    .length,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: ClipRect(
                            child: GameWidget<TrainRunnerGame>(
                              game: _game,
                              loadingBuilder: (_) => const RailLoadingIndicator(
                                key: Key('runner-game-loading'),
                                variant: RailLoadingVariant.game,
                                label: 'Menyiapkan lintasan',
                              ),
                            ),
                          ),
                        ),
                        ValueListenableBuilder<RunnerSnapshot>(
                          valueListenable: _snapshotNotifier,
                          builder: (context, snapshot, _) => _RunnerControls(
                            snapshot: snapshot,
                            compact: compact,
                            onJump: _jump,
                            onBoost: _boost,
                            onDownPressed: _pressDown,
                            onDownReleased: _releaseDown,
                          ),
                        ),
                      ],
                    ),
                    ValueListenableBuilder<RunnerSnapshot>(
                      valueListenable: _snapshotNotifier,
                      builder: (context, snapshot, _) {
                        if (snapshot.tutorialStep ==
                                RunnerTutorialStep.complete ||
                            _showLobby ||
                            _paused ||
                            _gameOver) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                          left: 0,
                          right: 0,
                          top: compact ? 151 : 165,
                          child: Center(
                            child: _TutorialHint(step: snapshot.tutorialStep),
                          ),
                        );
                      },
                    ),
                    if (_paused)
                      _GameOverlay(
                        key: const Key('runner-pause-overlay'),
                        title: 'Game Dijeda',
                        subtitle: 'Progres run tersimpan. Siap melanjutkan?',
                        primaryLabel: 'RESUME',
                        primaryIcon: Icons.play_arrow_rounded,
                        onPrimary: _resume,
                        onExit: _goBack,
                        muted: _muted,
                        onToggleMute: _toggleMute,
                        secondaryLabel: 'Ganti Skin',
                        onSecondary: _openLobby,
                      ),
                    if (_gameOver)
                      _GameOverlay(
                        key: const Key('runner-game-over-overlay'),
                        title: 'Run Selesai',
                        subtitle:
                            '${_snapshot.score} points · ${_snapshot.tickets} coins collected',
                        primaryLabel: 'PLAY AGAIN',
                        primaryIcon: Icons.replay_rounded,
                        onPrimary: _restart,
                        secondaryLabel: 'Ganti Skin',
                        onSecondary: _openLobby,
                        onExit: _goBack,
                      ),
                    ValueListenableBuilder<RunnerSnapshot>(
                      valueListenable: _snapshotNotifier,
                      builder: (context, snapshot, _) {
                        if (!snapshot.cityLabelVisible || _showLobby) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                          top: compact ? 142 : 154,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: _CityTransitionLabel(
                              city: snapshot.theme.city,
                            ),
                          ),
                        );
                      },
                    ),
                    if (_showLobby)
                      _RailAdventureLobby(
                        previewSkinId: _previewSkinId,
                        onBack: _goBack,
                        onStart: _startJourney,
                        onPreviewSkin: _previewSkin,
                        onEquipSkin: _equipPreviewSkin,
                        onBuySkin: _buyPreviewSkin,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RailAdventureLobby extends ConsumerWidget {
  const _RailAdventureLobby({
    required this.previewSkinId,
    required this.onBack,
    required this.onStart,
    required this.onPreviewSkin,
    required this.onEquipSkin,
    required this.onBuySkin,
  });

  final String previewSkinId;
  final VoidCallback onBack;
  final VoidCallback onStart;
  final ValueChanged<String> onPreviewSkin;
  final VoidCallback onEquipSkin;
  final VoidCallback onBuySkin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoControllerProvider);
    final selected = railAdventureSkinById(previewSkinId);
    final isOwned = state.unlockedRailAdventureSkinIds.contains(selected.id);
    final isEquipped = selected.id == state.selectedRailAdventureSkinId;
    final hasRequiredDistance =
        state.distanceKm >= selected.distanceRequirementKm;
    final hasRequiredCoins = state.railAdventureCoins >= selected.coinPrice;
    return Material(
      key: const Key('rail-adventure-lobby'),
      color: const Color(0xFF071A35),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 880;
          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D2B54), Color(0xFF07152B)],
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, compact ? 8 : 18, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Kembali ke Jelajah',
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: Colors.white,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x1FFFFFFF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'DEMO GARAGE',
                          style: TextStyle(
                            color: Color(0xFFB7D8FF),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Rail Adventure',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: compact ? 30 : 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Gambir  →  Yogyakarta',
                    style: TextStyle(
                      color: Color(0xFFB8CAE3),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: compact ? 7 : 11),
                  _RailRouteProgress(
                    score: state.trainRunnerBestScore,
                    completedMissionIds: state.completedRailAdventureMissionIds,
                  ),
                  SizedBox(height: compact ? 8 : 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    decoration: BoxDecoration(
                      color: const Color(0x12FFFFFF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0x24FFFFFF)),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: compact ? 132 : 164,
                          child: Image.asset(
                            selected.assetPath,
                            key: const Key('rail-selected-skin-preview'),
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),
                        Text(
                          selected.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected.inspiration,
                          style: const TextStyle(
                            color: Color(0xFF9EB2D0),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          selected.coinPrice == 0
                              ? 'Skin awal · gratis'
                              : '${selected.distanceRequirementKm} KM diperlukan  ·  ${selected.coinPrice} coin',
                          style: const TextStyle(
                            color: Color(0xFF75B6FF),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        if (isOwned)
                          SizedBox(
                            height: 34,
                            child: OutlinedButton.icon(
                              key: const Key('rail-equip-skin-button'),
                              onPressed: isEquipped ? null : onEquipSkin,
                              icon: Icon(
                                isEquipped
                                    ? Icons.check_circle_rounded
                                    : Icons.directions_railway_rounded,
                                size: 17,
                              ),
                              label: Text(isEquipped ? 'DIPAKAI' : 'GUNAKAN'),
                            ),
                          )
                        else
                          SizedBox(
                            height: 34,
                            child: FilledButton.icon(
                              key: const Key('rail-buy-skin-button'),
                              onPressed: onBuySkin,
                              icon: Icon(
                                hasRequiredDistance && hasRequiredCoins
                                    ? Icons.lock_open_rounded
                                    : Icons.lock_rounded,
                                size: 17,
                              ),
                              label: Text('BELI · ${selected.coinPrice} COIN'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 102,
                    child: ListView.separated(
                      key: const Key('rail-skin-list'),
                      scrollDirection: Axis.horizontal,
                      itemCount: railAdventureSkins.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final skin = railAdventureSkins[index];
                        final active = skin.id == selected.id;
                        final owned = state.unlockedRailAdventureSkinIds
                            .contains(skin.id);
                        return Semantics(
                          button: true,
                          selected: active,
                          label: 'Pilih skin ${skin.name}',
                          child: InkWell(
                            key: Key('rail-skin-${skin.id}'),
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => onPreviewSkin(skin.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 88,
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFF174C89)
                                    : const Color(0x12FFFFFF),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: active
                                      ? const Color(0xFF75B6FF)
                                      : const Color(0x22FFFFFF),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      skin.assetPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  Text(
                                    skin.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (!owned)
                                    const Icon(
                                      Icons.lock_rounded,
                                      color: Color(0xFFFFCE66),
                                      size: 13,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Capai KM Jelajah, lalu beli skin dengan coin permainan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF8FA6C7), fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _LobbyMetric(
                          label: 'BEST SCORE',
                          value: '${state.trainRunnerBestScore}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LobbyMetric(
                          label: 'SALDO COIN',
                          value: '${state.railAdventureCoins}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      key: const Key('rail-start-button'),
                      onPressed: isOwned && isEquipped ? onStart : null,
                      icon: Icon(
                        isOwned && isEquipped
                            ? Icons.play_arrow_rounded
                            : Icons.lock_rounded,
                      ),
                      label: Text(
                        !isOwned
                            ? 'BELI SKIN DULU'
                            : !isEquipped
                            ? 'GUNAKAN SKIN DULU'
                            : 'MULAI PERJALANAN',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2878DF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LobbyMetric extends StatelessWidget {
  const _LobbyMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0x0FFFFFFF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8FA6C7),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RailRouteProgress extends StatelessWidget {
  const _RailRouteProgress({
    required this.score,
    required this.completedMissionIds,
  });

  final int score;
  final Set<String> completedMissionIds;

  @override
  Widget build(BuildContext context) {
    const stops = [('Jakarta', 0), ('Cirebon', 4000), ('Yogyakarta', 8000)];
    return Container(
      key: const Key('rail-adventure-route-progress'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
      decoration: BoxDecoration(
        color: const Color(0x0FFFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x20FFFFFF)),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(5, (index) {
              if (index.isOdd) {
                final reached = score >= stops[(index + 1) ~/ 2].$2;
                return Expanded(
                  child: Container(
                    height: 2,
                    color: reached
                        ? const Color(0xFF65B3FF)
                        : const Color(0x345F7A9D),
                  ),
                );
              }
              final stopIndex = index ~/ 2;
              final reached = score >= stops[stopIndex].$2;
              return Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached
                      ? const Color(0xFF65B3FF)
                      : const Color(0xFF1A3558),
                  border: Border.all(color: const Color(0xFF9ECFFF)),
                ),
                child: reached
                    ? const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Colors.white,
                      )
                    : null,
              );
            }),
          ),
          const SizedBox(height: 5),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Jakarta', style: _routeLabelStyle),
              Text('Cirebon', style: _routeLabelStyle),
              Text('Yogyakarta', style: _routeLabelStyle),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 15,
                color: Color(0xFFFFD16A),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  nextRailAdventureMission(
                        completedMissionIds,
                      )?.objectiveLabel ??
                      'Semua misi kota selesai · kejar rekor baru',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFC5D7ED),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _routeLabelStyle = TextStyle(
    color: Color(0xFFAFC4DE),
    fontSize: 8,
    fontWeight: FontWeight.w700,
  );
}

class _RunnerMissionStrip extends StatelessWidget {
  const _RunnerMissionStrip({
    required this.snapshot,
    required this.mission,
    required this.completedCount,
  });

  final RunnerSnapshot snapshot;
  final RailAdventureMission? mission;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final current = mission;
    final progress = current == null
        ? 1.0
        : (snapshot.score / current.targetScore).clamp(0.0, 1.0);
    return Container(
      key: const Key('runner-mission-strip'),
      height: 38,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: const Color(0x19173561),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0x297FB7FF)),
      ),
      child: Row(
        children: [
          Icon(
            current == null ? Icons.verified_rounded : Icons.flag_outlined,
            size: 17,
            color: const Color(0xFFFFD36B),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current?.title ?? 'Semua misi kota selesai',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    backgroundColor: const Color(0x2AFFFFFF),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF69BAFF)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Text(
            '$completedCount/3',
            style: const TextStyle(
              color: Color(0xFFC8DBF2),
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CityTransitionLabel extends StatelessWidget {
  const _CityTransitionLabel({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('rail-city-transition'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xD9112D50),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0x557CB9FF)),
      ),
      child: Text(
        'Memasuki $city',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RunnerToolbar extends StatelessWidget {
  const _RunnerToolbar({
    required this.city,
    required this.onBack,
    required this.onPause,
  });

  final String city;
  final VoidCallback onBack;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Kembali ke Jelajah Nusantara',
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: AppColors.white,
            ),
            Container(width: 1, height: 25, color: const Color(0x44FFFFFF)),
            const SizedBox(width: 12),
            const Icon(Icons.location_on_outlined, color: Color(0xFFC2A7FF)),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'RAIL ADVENTURE  ·  $city',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontSize: 12,
                  letterSpacing: .25,
                ),
              ),
            ),
            IconButton.filled(
              key: const Key('runner-pause-button'),
              tooltip: 'Jeda game',
              onPressed: onPause,
              icon: const Icon(Icons.pause_rounded, size: 21),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF405CCE),
                foregroundColor: AppColors.white,
                fixedSize: const Size.square(38),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                  side: const BorderSide(color: Color(0x55FFFFFF)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreHud extends StatelessWidget {
  const _ScoreHud({required this.snapshot, required this.compact});

  final RunnerSnapshot snapshot;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 62 : 66,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 6 : 8),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0x2EFFFFFF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'SCORE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7,
                  ),
                ),
                Text(
                  _formatScore(snapshot.score),
                  key: const Key('runner-score'),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.white,
                    fontSize: compact ? 24 : 28,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Container(
            key: const Key('runner-ticket-count'),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x12FFFFFF),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0x667D9CFF)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFFFCD56),
                  size: 22,
                ),
                const SizedBox(width: 7),
                Text(
                  '${snapshot.tickets}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatScore(int score) {
    final raw = score.toString();
    if (raw.length <= 3) return raw;
    return '${raw.substring(0, raw.length - 3)},${raw.substring(raw.length - 3)}';
  }
}

class _RunnerControls extends StatelessWidget {
  const _RunnerControls({
    required this.snapshot,
    required this.compact,
    required this.onJump,
    required this.onBoost,
    required this.onDownPressed,
    required this.onDownReleased,
  });

  final RunnerSnapshot snapshot;
  final bool compact;
  final VoidCallback onJump;
  final VoidCallback onBoost;
  final VoidCallback onDownPressed;
  final VoidCallback onDownReleased;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 112.0 : 132.0;
    final buttonSize = compact ? 72.0 : 86.0;
    return Container(
      height: height,
      padding: EdgeInsets.fromLTRB(24, 8, 24, compact ? 8 : 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF24115E), Color(0xFF1C0C4C)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _RoundGameButton(
            key: const Key('runner-jump-button'),
            tooltip: 'Lompat',
            icon: Icons.arrow_upward_rounded,
            size: buttonSize,
            onPressed: onJump,
          ),
          _BoostButton(
            key: const Key('runner-boost-button'),
            size: compact ? 76 : 88,
            snapshot: snapshot,
            onPressed: snapshot.canBoost ? onBoost : null,
          ),
          _HoldGameButton(
            key: const Key('runner-fast-fall-button'),
            tooltip: snapshot.isDucking
                ? 'Release to stand'
                : 'Duck or fast fall',
            icon: Icons.arrow_downward_rounded,
            size: buttonSize,
            active: snapshot.isDucking,
            onPressed: onDownPressed,
            onReleased: onDownReleased,
          ),
        ],
      ),
    );
  }
}

class _RoundGameButton extends StatelessWidget {
  const _RoundGameButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: size * .42),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        foregroundColor: AppColors.white,
        backgroundColor: const Color(0x12FFFFFF),
        side: const BorderSide(color: Color(0x3DFFFFFF)),
        elevation: 0,
      ),
    );
  }
}

class _HoldGameButton extends StatelessWidget {
  const _HoldGameButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.active,
    required this.onPressed,
    required this.onReleased,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final bool active;
  final VoidCallback onPressed;
  final VoidCallback onReleased;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Listener(
          onPointerDown: (_) => onPressed(),
          onPointerUp: (_) => onReleased(),
          onPointerCancel: (_) => onReleased(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? const Color(0x334E86FF) : const Color(0x12FFFFFF),
              border: Border.all(
                color: active
                    ? const Color(0xAA83B4FF)
                    : const Color(0x3DFFFFFF),
              ),
            ),
            child: Icon(icon, size: size * .42, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

class _BoostButton extends StatelessWidget {
  const _BoostButton({
    required this.size,
    required this.snapshot,
    required this.onPressed,
    super.key,
  });

  final double size;
  final RunnerSnapshot snapshot;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cooldown = snapshot.boostCooldown.ceil();
    return Semantics(
      button: true,
      label: snapshot.canBoost
          ? 'Activate boost'
          : 'Boost ready in $cooldown seconds',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.square(
              dimension: size,
              child: CircularProgressIndicator(
                value: snapshot.boostProgress,
                strokeWidth: 2.5,
                backgroundColor: const Color(0x2FFFFFFF),
                valueColor: AlwaysStoppedAnimation(
                  snapshot.isBoosting
                      ? const Color(0xFF9BDFFF)
                      : const Color(0xFF7195FF),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Material(
                color: snapshot.isBoosting
                    ? const Color(0xFF397DEB)
                    : const Color(0xFF4165DF),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkResponse(
                  onTap: onPressed,
                  containedInkWell: true,
                  highlightShape: BoxShape.circle,
                  radius: size / 2,
                  child: SizedBox.expand(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          color: onPressed == null
                              ? const Color(0x99FFFFFF)
                              : AppColors.white,
                          size: size * .31,
                        ),
                        Text(
                          snapshot.isBoosting
                              ? 'BOOSTING'
                              : onPressed == null
                              ? '${cooldown}s'
                              : 'BOOST',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: size < 85 ? 9 : 10,
                              ),
                        ),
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

class _TutorialHint extends StatelessWidget {
  const _TutorialHint({required this.step});

  final RunnerTutorialStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('runner-tutorial-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xD91A104B),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0x527D9CFF)),
      ),
      child: Text(switch (step) {
        RunnerTutorialStep.jump => 'Tap ↑ saat rintangan mendekat',
        RunnerTutorialStep.collect => 'Ikuti lengkungan coin',
        RunnerTutorialStep.duck => 'Tahan ↓ untuk merunduk di bawah sinyal',
        RunnerTutorialStep.boost => 'Boost menghancurkan rintangan',
        RunnerTutorialStep.complete => '',
      }, style: const TextStyle(color: AppColors.white, fontSize: 11)),
    );
  }
}

class _GameOverlay extends StatelessWidget {
  const _GameOverlay({
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.onExit,
    this.muted,
    this.onToggleMute,
    super.key,
  });

  final String title;
  final String subtitle;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final VoidCallback onExit;
  final bool? muted;
  final VoidCallback? onToggleMute;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xB20B062B),
      child: Center(
        child: Container(
          width: 310,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF44229B), Color(0xFF241068)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x55FFFFFF)),
            boxShadow: const [
              BoxShadow(color: Color(0x88000000), blurRadius: 30),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.directions_railway_rounded,
                color: Color(0xFFFFCF62),
                size: 42,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFD5CCFF),
                ),
              ),
              if (onToggleMute != null) ...[
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: onToggleMute,
                  icon: Icon(
                    muted == true
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                  ),
                  label: Text(muted == true ? 'Sound off' : 'Sound on'),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onPrimary,
                  icon: Icon(primaryIcon),
                  label: Text(primaryLabel),
                ),
              ),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel)),
              IconButton(
                tooltip: 'Keluar dari game',
                onPressed: onExit,
                icon: const Icon(Icons.close_rounded),
                color: const Color(0xFFC7BDF7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _RunnerMusicState { stopped, starting, playing, paused, muted }

class _RunnerAudio {
  final AudioPlayer _music = AudioPlayer(playerId: 'runner-music');
  final Map<RunnerCue, AudioPlayer> _effects = {
    for (final cue in RunnerCue.values)
      cue: AudioPlayer(playerId: 'runner-${cue.name}'),
  };
  Future<AudioPool>? _coinPool;
  _RunnerMusicState _state = _RunnerMusicState.stopped;
  Future<void>? _startOperation;

  static const String _root = 'audio/games/train_runner/';

  Future<void> ensureMusicPlaying() {
    if (_state == _RunnerMusicState.muted ||
        _state == _RunnerMusicState.playing) {
      return Future.value();
    }
    final pending = _startOperation;
    if (pending != null) return pending;

    final shouldResume = _state == _RunnerMusicState.paused;
    _state = _RunnerMusicState.starting;
    final operation = _startOrResume(shouldResume: shouldResume);
    _startOperation = operation;
    return operation;
  }

  Future<void> _startOrResume({required bool shouldResume}) async {
    try {
      if (shouldResume) {
        await _music.resume();
      } else {
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.setVolume(.42);
        await _music.play(AssetSource('${_root}green_hills_arrival_web.mp3'));
      }
      if (_state != _RunnerMusicState.muted) {
        _state = _RunnerMusicState.playing;
      }
    } catch (_) {
      if (_state != _RunnerMusicState.muted) {
        _state = shouldResume
            ? _RunnerMusicState.paused
            : _RunnerMusicState.stopped;
      }
    } finally {
      _startOperation = null;
    }
  }

  Future<void> pauseMusic() async {
    if (_state == _RunnerMusicState.stopped ||
        _state == _RunnerMusicState.muted) {
      return;
    }
    final pending = _startOperation;
    if (pending != null) await pending;
    if (_state == _RunnerMusicState.muted ||
        _state == _RunnerMusicState.stopped) {
      return;
    }
    try {
      await _music.pause();
      _state = _RunnerMusicState.paused;
    } catch (_) {
      _state = _RunnerMusicState.paused;
    }
  }

  Future<void> resumeMusic() async {
    if (_state == _RunnerMusicState.paused) await ensureMusicPlaying();
  }

  Future<void> playCue(RunnerCue cue) async {
    if (_state == _RunnerMusicState.muted) return;
    final name = switch (cue) {
      RunnerCue.jump => 'jump.wav',
      RunnerCue.coin => 'coin.wav',
      RunnerCue.boost => 'boost.wav',
      RunnerCue.landing => 'landing.wav',
      RunnerCue.collision => 'collision.wav',
      RunnerCue.obstacleBreak => 'collision.wav',
    };
    if (cue == RunnerCue.coin) {
      try {
        final pool = await (_coinPool ??= AudioPool.createFromAsset(
          path: '${_root}coin.wav',
          minPlayers: 2,
          maxPlayers: 3,
        ));
        await pool.start(volume: .42);
        return;
      } catch (_) {
        // Fall back to the dedicated player below when a platform cannot
        // initialize an audio pool.
      }
    }
    try {
      final player = _effects[cue]!;
      await player.stop();
      await player.setVolume(cue == RunnerCue.coin ? .42 : .55);
      await player.play(AssetSource('$_root$name'));
    } catch (_) {}
  }

  Future<void> setMuted(bool muted, {required bool resumeWhenEnabled}) async {
    if (muted) {
      try {
        await _music.pause();
      } catch (_) {}
      _state = _RunnerMusicState.muted;
      for (final player in _effects.values) {
        try {
          await player.stop();
        } catch (_) {}
      }
    } else {
      _state = _RunnerMusicState.paused;
      if (resumeWhenEnabled) await ensureMusicPlaying();
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    final coinPool = _coinPool;
    if (coinPool != null) {
      try {
        await (await coinPool).dispose();
      } catch (_) {}
    }
    for (final player in _effects.values) {
      await player.dispose();
    }
  }
}
