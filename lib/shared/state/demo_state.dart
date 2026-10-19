import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_achievements.dart';
import '../../data/mock/mock_assistant.dart';
import '../../data/mock/mock_customer.dart';
import '../../data/mock/mock_journey.dart';
import '../../data/models/assistant_message.dart';
import '../../data/models/customer_profile.dart';
import '../../data/models/journey.dart';
import '../../features/train_runner/domain/rail_adventure_catalog.dart';
import '../../features/puzzle_jalur/data/rail_rush_progress_store.dart';
import '../../features/puzzle_jalur/domain/rail_rush_progress.dart';

enum JelajahCategory { distance, cities, events, hidden }

class DemoState {
  const DemoState({
    required this.customer,
    required this.journey,
    required this.journeyStatus,
    required this.distanceKm,
    required this.arrivalReminderEnabled,
    required this.assistantMessages,
    required this.jelajahCategory,
    required this.trainRunnerBestScore,
    required this.trainRunnerBestTickets,
    required this.trainRunnerCompleted,
    required this.selectedRailAdventureSkinId,
    required this.railAdventureCoins,
    required this.unlockedRailAdventureSkinIds,
    required this.puzzleJalurCompleted,
    required this.jelajahGamePoints,
    required this.railRushHighestUnlockedLevel,
    required this.railRushBestStars,
    required this.railRushBestMoves,
    required this.railRushBestScores,
    required this.railRushStationStampIds,
    required this.railRushCleanWinLevelIds,
    required this.railRushBadgeUnlocked,
    required this.railRushEffectsEnabled,
    required this.railRushDailyStreak,
    required this.railRushLastDailyDate,
    required this.railRushLastDailyScore,
    required this.railRushAttempts,
    required this.railRushLastLevel,
  });

  factory DemoState.initial({
    RailRushProgress progress = const RailRushProgress(),
  }) => DemoState(
    customer: MockCustomer.rina,
    journey: MockJourney.jakartaToYogyakarta,
    journeyStatus: JourneyStatus.inProgress,
    distanceKm: MockAchievements.initialDistanceKm,
    arrivalReminderEnabled: false,
    assistantMessages: MockAssistant.seededMessages,
    jelajahCategory: JelajahCategory.distance,
    trainRunnerBestScore: 0,
    trainRunnerBestTickets: 0,
    trainRunnerCompleted: false,
    selectedRailAdventureSkinId: 'pelopor',
    railAdventureCoins: 0,
    unlockedRailAdventureSkinIds: {'pelopor'},
    puzzleJalurCompleted: progress.campaignCompleted,
    jelajahGamePoints: progress.campaignCompleted ? 50 : 0,
    railRushHighestUnlockedLevel: progress.highestUnlockedLevel,
    railRushBestStars: progress.bestStars,
    railRushBestMoves: progress.bestMoves,
    railRushBestScores: progress.bestScores,
    railRushStationStampIds: progress.completedLevelIds,
    railRushCleanWinLevelIds: progress.cleanWinLevelIds,
    railRushBadgeUnlocked: progress.badgeUnlocked,
    railRushEffectsEnabled: progress.effectsEnabled,
    railRushDailyStreak: progress.dailyStreak,
    railRushLastDailyDate: progress.lastDailyDate,
    railRushLastDailyScore: progress.lastDailyScore,
    railRushAttempts: progress.attempts,
    railRushLastLevel: progress.lastLevel,
  );

  final CustomerProfile customer;
  final Journey journey;
  final JourneyStatus journeyStatus;
  final int distanceKm;
  final bool arrivalReminderEnabled;
  final List<AssistantMessage> assistantMessages;
  final JelajahCategory jelajahCategory;
  final int trainRunnerBestScore;
  final int trainRunnerBestTickets;
  final bool trainRunnerCompleted;
  final String selectedRailAdventureSkinId;
  final int railAdventureCoins;
  final Set<String> unlockedRailAdventureSkinIds;
  final bool puzzleJalurCompleted;
  final int jelajahGamePoints;
  final int railRushHighestUnlockedLevel;
  final Map<int, int> railRushBestStars;
  final Map<int, int> railRushBestMoves;
  final Map<int, int> railRushBestScores;
  final Set<int> railRushStationStampIds;
  final Set<int> railRushCleanWinLevelIds;
  final bool railRushBadgeUnlocked;
  final bool railRushEffectsEnabled;
  final int railRushDailyStreak;
  final String? railRushLastDailyDate;
  final int railRushLastDailyScore;
  final Map<int, int> railRushAttempts;
  final int railRushLastLevel;

  RailRushProgress get railRushProgress => RailRushProgress(
    highestUnlockedLevel: railRushHighestUnlockedLevel,
    completedLevelIds: railRushStationStampIds,
    bestStars: railRushBestStars,
    bestMoves: railRushBestMoves,
    bestScores: railRushBestScores,
    cleanWinLevelIds: railRushCleanWinLevelIds,
    badgeUnlocked: railRushBadgeUnlocked,
    effectsEnabled: railRushEffectsEnabled,
    dailyStreak: railRushDailyStreak,
    lastDailyDate: railRushLastDailyDate,
    lastDailyScore: railRushLastDailyScore,
    lastLevel: railRushLastLevel,
    attempts: railRushAttempts,
    campaignCompleted: puzzleJalurCompleted,
  );

  bool get isJourneyComplete => journeyStatus == JourneyStatus.completed;
  bool get isYogyakartaExplorerUnlocked => isJourneyComplete;
  bool get isFreeMealVoucherUnlocked => isJourneyComplete;
  bool get areGamesAvailable =>
      journeyStatus == JourneyStatus.inProgress ||
      journeyStatus == JourneyStatus.completed;

  DemoState copyWith({
    JourneyStatus? journeyStatus,
    int? distanceKm,
    bool? arrivalReminderEnabled,
    List<AssistantMessage>? assistantMessages,
    JelajahCategory? jelajahCategory,
    int? trainRunnerBestScore,
    int? trainRunnerBestTickets,
    bool? trainRunnerCompleted,
    String? selectedRailAdventureSkinId,
    int? railAdventureCoins,
    Set<String>? unlockedRailAdventureSkinIds,
    bool? puzzleJalurCompleted,
    int? jelajahGamePoints,
    int? railRushHighestUnlockedLevel,
    Map<int, int>? railRushBestStars,
    Map<int, int>? railRushBestMoves,
    Map<int, int>? railRushBestScores,
    Set<int>? railRushStationStampIds,
    Set<int>? railRushCleanWinLevelIds,
    bool? railRushBadgeUnlocked,
    bool? railRushEffectsEnabled,
    int? railRushDailyStreak,
    String? railRushLastDailyDate,
    int? railRushLastDailyScore,
    Map<int, int>? railRushAttempts,
    int? railRushLastLevel,
  }) {
    return DemoState(
      customer: customer,
      journey: journey,
      journeyStatus: journeyStatus ?? this.journeyStatus,
      distanceKm: distanceKm ?? this.distanceKm,
      arrivalReminderEnabled:
          arrivalReminderEnabled ?? this.arrivalReminderEnabled,
      assistantMessages: assistantMessages ?? this.assistantMessages,
      jelajahCategory: jelajahCategory ?? this.jelajahCategory,
      trainRunnerBestScore: trainRunnerBestScore ?? this.trainRunnerBestScore,
      trainRunnerBestTickets:
          trainRunnerBestTickets ?? this.trainRunnerBestTickets,
      trainRunnerCompleted: trainRunnerCompleted ?? this.trainRunnerCompleted,
      selectedRailAdventureSkinId:
          selectedRailAdventureSkinId ?? this.selectedRailAdventureSkinId,
      railAdventureCoins: railAdventureCoins ?? this.railAdventureCoins,
      unlockedRailAdventureSkinIds:
          unlockedRailAdventureSkinIds ?? this.unlockedRailAdventureSkinIds,
      puzzleJalurCompleted: puzzleJalurCompleted ?? this.puzzleJalurCompleted,
      jelajahGamePoints: jelajahGamePoints ?? this.jelajahGamePoints,
      railRushHighestUnlockedLevel:
          railRushHighestUnlockedLevel ?? this.railRushHighestUnlockedLevel,
      railRushBestStars: railRushBestStars ?? this.railRushBestStars,
      railRushBestMoves: railRushBestMoves ?? this.railRushBestMoves,
      railRushBestScores: railRushBestScores ?? this.railRushBestScores,
      railRushStationStampIds:
          railRushStationStampIds ?? this.railRushStationStampIds,
      railRushCleanWinLevelIds:
          railRushCleanWinLevelIds ?? this.railRushCleanWinLevelIds,
      railRushBadgeUnlocked:
          railRushBadgeUnlocked ?? this.railRushBadgeUnlocked,
      railRushEffectsEnabled:
          railRushEffectsEnabled ?? this.railRushEffectsEnabled,
      railRushDailyStreak: railRushDailyStreak ?? this.railRushDailyStreak,
      railRushLastDailyDate:
          railRushLastDailyDate ?? this.railRushLastDailyDate,
      railRushLastDailyScore:
          railRushLastDailyScore ?? this.railRushLastDailyScore,
      railRushAttempts: railRushAttempts ?? this.railRushAttempts,
      railRushLastLevel: railRushLastLevel ?? this.railRushLastLevel,
    );
  }
}

class DemoController extends Notifier<DemoState> {
  @override
  DemoState build() =>
      DemoState.initial(progress: ref.watch(initialRailRushProgressProvider));

  void _persistRailRush() {
    unawaited(
      ref.read(railRushProgressStoreProvider).save(state.railRushProgress),
    );
  }

  void completeJourney() {
    if (state.isJourneyComplete) return;
    state = state.copyWith(
      journeyStatus: JourneyStatus.completed,
      distanceKm: state.distanceKm + state.journey.distanceRewardKm,
    );
  }

  void toggleArrivalReminder() {
    state = state.copyWith(
      arrivalReminderEnabled: !state.arrivalReminderEnabled,
    );
  }

  void selectJelajahCategory(JelajahCategory category) {
    state = state.copyWith(jelajahCategory: category);
  }

  String? submitAssistantPrompt(String prompt) {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return null;

    final sequence = state.assistantMessages.length;
    final pendingId = 'assistant-$sequence';
    state = state.copyWith(
      assistantMessages: [
        ...state.assistantMessages,
        AssistantMessage(
          id: 'customer-$sequence',
          author: AssistantAuthor.customer,
          text: trimmed,
          timeLabel: '09:43',
        ),
        AssistantMessage(
          id: pendingId,
          author: AssistantAuthor.assistant,
          text: '',
          timeLabel: '09:43',
          status: AssistantMessageStatus.typing,
        ),
      ],
    );
    return pendingId;
  }

  void completeAssistantReply({
    required String messageId,
    required String prompt,
  }) {
    var changed = false;
    final messages = state.assistantMessages
        .map((message) {
          if (message.id != messageId ||
              message.status != AssistantMessageStatus.typing) {
            return message;
          }
          changed = true;
          return message.copyWith(
            text: MockAssistant.responseFor(prompt),
            status: AssistantMessageStatus.delivered,
          );
        })
        .toList(growable: false);
    if (changed) state = state.copyWith(assistantMessages: messages);
  }

  void resetAssistantConversation() {
    state = state.copyWith(assistantMessages: MockAssistant.seededMessages);
  }

  void recordTrainRunnerRun({required int score, required int tickets}) {
    state = state.copyWith(
      trainRunnerBestScore: score > state.trainRunnerBestScore
          ? score
          : state.trainRunnerBestScore,
      trainRunnerBestTickets: tickets > state.trainRunnerBestTickets
          ? tickets
          : state.trainRunnerBestTickets,
      trainRunnerCompleted: true,
      railAdventureCoins: state.railAdventureCoins + tickets,
    );
  }

  void selectRailAdventureSkin(String id) {
    if (!railAdventureSkins.any((skin) => skin.id == id)) return;
    if (!state.unlockedRailAdventureSkinIds.contains(id)) return;
    state = state.copyWith(selectedRailAdventureSkinId: id);
  }

  RailAdventurePurchaseResult purchaseRailAdventureSkin(String id) {
    final matching = railAdventureSkins.where((skin) => skin.id == id);
    if (matching.isEmpty) return RailAdventurePurchaseResult.unknownSkin;
    if (state.unlockedRailAdventureSkinIds.contains(id)) {
      selectRailAdventureSkin(id);
      return RailAdventurePurchaseResult.alreadyOwned;
    }
    final skin = matching.first;
    if (state.distanceKm < skin.distanceRequirementKm) {
      return RailAdventurePurchaseResult.notEnoughKilometers;
    }
    if (state.railAdventureCoins < skin.coinPrice) {
      return RailAdventurePurchaseResult.notEnoughCoins;
    }
    state = state.copyWith(
      railAdventureCoins: state.railAdventureCoins - skin.coinPrice,
      unlockedRailAdventureSkinIds: {
        ...state.unlockedRailAdventureSkinIds,
        skin.id,
      },
      selectedRailAdventureSkinId: skin.id,
    );
    return RailAdventurePurchaseResult.purchased;
  }

  void completePuzzleJalur() {
    if (state.puzzleJalurCompleted) return;
    state = state.copyWith(
      puzzleJalurCompleted: true,
      jelajahGamePoints: state.jelajahGamePoints + 50,
    );
  }

  void recordRailRushLevel({
    required int levelId,
    required int stars,
    required int moves,
    int score = 0,
    int hintsUsed = 0,
    bool isDaily = false,
    String? dateUtc,
  }) {
    if (levelId < 1 || levelId > 5) return;
    if (isDaily) {
      final date = dateUtc;
      if (date == null) return;
      var streak = state.railRushDailyStreak;
      if (state.railRushLastDailyDate != date) {
        final today = DateTime.tryParse('${date}T00:00:00Z');
        final previous = today?.subtract(const Duration(days: 1));
        final yesterday = previous?.toIso8601String().substring(0, 10);
        streak = state.railRushLastDailyDate == yesterday ? streak + 1 : 1;
      }
      state = state.copyWith(
        railRushDailyStreak: streak,
        railRushLastDailyDate: date,
        railRushLastDailyScore: score > state.railRushLastDailyScore
            ? score
            : state.railRushLastDailyScore,
      );
      _persistRailRush();
      return;
    }
    final previousStars = state.railRushBestStars[levelId] ?? 0;
    final previousMoves = state.railRushBestMoves[levelId];
    final previousScore = state.railRushBestScores[levelId] ?? 0;
    final bestStars = Map<int, int>.of(state.railRushBestStars);
    final bestMoves = Map<int, int>.of(state.railRushBestMoves);
    final bestScores = Map<int, int>.of(state.railRushBestScores);
    if (stars > previousStars) bestStars[levelId] = stars;
    if (previousMoves == null || moves < previousMoves) {
      bestMoves[levelId] = moves;
    }
    if (score > previousScore) bestScores[levelId] = score;
    state = state.copyWith(
      railRushBestStars: bestStars,
      railRushBestMoves: bestMoves,
      railRushBestScores: bestScores,
      railRushStationStampIds: {...state.railRushStationStampIds, levelId},
      railRushCleanWinLevelIds: hintsUsed == 0
          ? {...state.railRushCleanWinLevelIds, levelId}
          : state.railRushCleanWinLevelIds,
      railRushHighestUnlockedLevel:
          (levelId < 5 ? levelId + 1 : 5) > state.railRushHighestUnlockedLevel
          ? (levelId < 5 ? levelId + 1 : 5)
          : state.railRushHighestUnlockedLevel,
      railRushBadgeUnlocked: state.railRushBadgeUnlocked || levelId == 5,
      railRushLastLevel: levelId < 5 ? levelId + 1 : 5,
    );
    if (levelId == 5) completePuzzleJalur();
    _persistRailRush();
  }

  void advanceRailRushAttempt(int levelId) {
    if (levelId < 1 || levelId > 5) return;
    final attempts = Map<int, int>.of(state.railRushAttempts);
    attempts[levelId] = (attempts[levelId] ?? 0) + 1;
    state = state.copyWith(railRushAttempts: attempts);
    _persistRailRush();
  }

  void setRailRushEffectsEnabled(bool enabled) {
    state = state.copyWith(railRushEffectsEnabled: enabled);
    _persistRailRush();
  }

  void resetDemo() {
    state = DemoState.initial();
    unawaited(ref.read(railRushProgressStoreProvider).clear());
  }
}

final initialRailRushProgressProvider = Provider<RailRushProgress>(
  (_) => const RailRushProgress(),
);

final railRushProgressStoreProvider = Provider<RailRushProgressStore>(
  (_) => RailRushProgressStore(),
);

final demoControllerProvider = NotifierProvider<DemoController, DemoState>(
  DemoController.new,
);
