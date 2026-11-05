import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_achievements.dart';
import '../../data/mock/mock_assistant.dart';
import '../../data/mock/mock_customer.dart';
import '../../data/mock/mock_journey.dart';
import '../../data/models/assistant_message.dart';
import '../../data/models/customer_profile.dart';
import '../../data/models/daily_engagement.dart';
import '../../data/models/engagement.dart';
import '../../data/models/journey.dart';
import '../../data/models/loyalty_wallet.dart';
import '../../data/models/smart_journey.dart';
import '../../features/train_runner/domain/rail_adventure_catalog.dart';
import '../../features/puzzle_jalur/data/rail_rush_progress_store.dart';
import '../../features/puzzle_jalur/domain/rail_rush_progress.dart';
import 'demo_persistence.dart';

enum JelajahCategory { distance, cities, events, hidden }

class DemoState {
  const DemoState({
    required this.customer,
    required this.journey,
    required this.journeyStatus,
    required this.journeyLifecycle,
    required this.smartJourneyPreferences,
    required this.loyaltyWallet,
    required this.partnerOffers,
    required this.savedJourneyIdeaIds,
    required this.mudikJourneyStarted,
    required this.engagementEvents,
    required this.dailyEngagement,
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
    required this.completedRailAdventureMissionIds,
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
    required this.railRushTutorialSeen,
  });

  factory DemoState.initial({
    RailRushProgress progress = const RailRushProgress(),
    DemoPersistedState? persisted,
  }) {
    final railRush = persisted?.railRushProgress ?? progress;
    final lifecycle = persisted?.journeyLifecycle ?? JourneyLifecycle.active;
    final completed = lifecycle == JourneyLifecycle.completed;
    final addedOfferIds = persisted?.addedPartnerOfferIds ?? const <String>{};
    final unlockedSkinIds =
        persisted?.unlockedRailAdventureSkinIds ?? {'pelopor'};
    final requestedSkinId = persisted?.selectedRailAdventureSkinId;
    final selectedSkinId =
        requestedSkinId != null &&
            unlockedSkinIds.contains(requestedSkinId) &&
            railAdventureSkins.any((skin) => skin.id == requestedSkinId)
        ? requestedSkinId
        : 'pelopor';
    return DemoState(
      customer: MockCustomer.rina,
      journey: MockJourney.jakartaToYogyakarta,
      journeyStatus: completed
          ? JourneyStatus.completed
          : JourneyStatus.inProgress,
      journeyLifecycle: lifecycle,
      smartJourneyPreferences:
          persisted?.preferences ?? const SmartJourneyPreferences(),
      loyaltyWallet:
          persisted?.loyaltyWallet ??
          LoyaltyWallet.initial(
            openingBalance: MockCustomer.rina.railPoints,
            railRushCompleted: railRush.campaignCompleted,
          ),
      partnerOffers: [
        if (addedOfferIds.contains(railFoodJourneyOffer.id))
          railFoodJourneyOffer.copyWith(status: PartnerOfferStatus.added)
        else
          railFoodJourneyOffer,
      ],
      savedJourneyIdeaIds: persisted?.savedJourneyIdeaIds ?? const {},
      mudikJourneyStarted: persisted?.mudikJourneyStarted ?? false,
      engagementEvents: persisted?.engagementEvents ?? const [],
      dailyEngagement:
          persisted?.dailyEngagement ?? const DailyEngagementProgress(),
      distanceKm: persisted?.distanceKm ?? MockAchievements.initialDistanceKm,
      arrivalReminderEnabled: persisted?.preferences.arrivalReminder ?? false,
      assistantMessages: MockAssistant.seededMessages,
      jelajahCategory: JelajahCategory.distance,
      trainRunnerBestScore: persisted?.trainRunnerBestScore ?? 0,
      trainRunnerBestTickets: persisted?.trainRunnerBestTickets ?? 0,
      trainRunnerCompleted: persisted?.trainRunnerCompleted ?? false,
      selectedRailAdventureSkinId: selectedSkinId,
      railAdventureCoins: persisted?.railAdventureCoins ?? 0,
      unlockedRailAdventureSkinIds: unlockedSkinIds,
      completedRailAdventureMissionIds:
          persisted?.completedRailAdventureMissionIds ?? const {},
      puzzleJalurCompleted: railRush.campaignCompleted,
      jelajahGamePoints: railRush.campaignCompleted ? 50 : 0,
      railRushHighestUnlockedLevel: railRush.highestUnlockedLevel,
      railRushBestStars: railRush.bestStars,
      railRushBestMoves: railRush.bestMoves,
      railRushBestScores: railRush.bestScores,
      railRushStationStampIds: railRush.completedLevelIds,
      railRushCleanWinLevelIds: railRush.cleanWinLevelIds,
      railRushBadgeUnlocked: railRush.badgeUnlocked,
      railRushEffectsEnabled: railRush.effectsEnabled,
      railRushDailyStreak: railRush.dailyStreak,
      railRushLastDailyDate: railRush.lastDailyDate,
      railRushLastDailyScore: railRush.lastDailyScore,
      railRushAttempts: railRush.attempts,
      railRushLastLevel: railRush.lastLevel,
      railRushTutorialSeen: railRush.tutorialSeen,
    );
  }

  final CustomerProfile customer;
  final Journey journey;
  final JourneyStatus journeyStatus;
  final JourneyLifecycle journeyLifecycle;
  final SmartJourneyPreferences smartJourneyPreferences;
  final LoyaltyWallet loyaltyWallet;
  final List<PartnerOffer> partnerOffers;
  final Set<String> savedJourneyIdeaIds;
  final bool mudikJourneyStarted;
  final List<EngagementEvent> engagementEvents;
  final DailyEngagementProgress dailyEngagement;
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
  final Set<String> completedRailAdventureMissionIds;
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
  final bool railRushTutorialSeen;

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
    tutorialSeen: railRushTutorialSeen,
  );

  DemoPersistedState get persistedState => DemoPersistedState(
    journeyLifecycle: journeyLifecycle,
    distanceKm: distanceKm,
    preferences: smartJourneyPreferences.copyWith(
      arrivalReminder: arrivalReminderEnabled,
    ),
    loyaltyWallet: loyaltyWallet,
    trainRunnerBestScore: trainRunnerBestScore,
    trainRunnerBestTickets: trainRunnerBestTickets,
    trainRunnerCompleted: trainRunnerCompleted,
    selectedRailAdventureSkinId: selectedRailAdventureSkinId,
    railAdventureCoins: railAdventureCoins,
    unlockedRailAdventureSkinIds: unlockedRailAdventureSkinIds,
    completedRailAdventureMissionIds: completedRailAdventureMissionIds,
    railRushProgress: railRushProgress,
    addedPartnerOfferIds: partnerOffers
        .where((offer) => offer.status == PartnerOfferStatus.added)
        .map((offer) => offer.id)
        .toSet(),
    savedJourneyIdeaIds: savedJourneyIdeaIds,
    mudikJourneyStarted: mudikJourneyStarted,
    engagementEvents: engagementEvents,
    dailyEngagement: dailyEngagement,
  );

  bool get isJourneyComplete => journeyStatus == JourneyStatus.completed;
  int get trainRunnerBestCoins => trainRunnerBestTickets;
  bool get isYogyakartaExplorerUnlocked => isJourneyComplete;
  int get railPoints => loyaltyWallet.balance;
  bool get isFreeMealVoucherUnlocked {
    final status = loyaltyWallet.rewardById('free-meal-voucher')?.status;
    return status == RewardStatus.available || status == RewardStatus.redeemed;
  }

  bool get areGamesAvailable =>
      journeyStatus == JourneyStatus.inProgress ||
      journeyStatus == JourneyStatus.completed;
  int get mudikJourneyProgress {
    if (!mudikJourneyStarted) return 0;
    return [
      isJourneyComplete,
      trainRunnerCompleted,
      puzzleJalurCompleted,
    ].where((complete) => complete).length;
  }

  PartnerOffer? partnerOfferById(String id) {
    for (final offer in partnerOffers) {
      if (offer.id == id) return offer;
    }
    return null;
  }

  bool isJourneyIdeaSaved(String id) => savedJourneyIdeaIds.contains(id);

  DemoState copyWith({
    JourneyStatus? journeyStatus,
    JourneyLifecycle? journeyLifecycle,
    SmartJourneyPreferences? smartJourneyPreferences,
    LoyaltyWallet? loyaltyWallet,
    List<PartnerOffer>? partnerOffers,
    Set<String>? savedJourneyIdeaIds,
    bool? mudikJourneyStarted,
    List<EngagementEvent>? engagementEvents,
    DailyEngagementProgress? dailyEngagement,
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
    Set<String>? completedRailAdventureMissionIds,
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
    bool? railRushTutorialSeen,
  }) {
    return DemoState(
      customer: customer,
      journey: journey,
      journeyStatus: journeyStatus ?? this.journeyStatus,
      journeyLifecycle: journeyLifecycle ?? this.journeyLifecycle,
      smartJourneyPreferences:
          smartJourneyPreferences ?? this.smartJourneyPreferences,
      loyaltyWallet: loyaltyWallet ?? this.loyaltyWallet,
      partnerOffers: partnerOffers ?? this.partnerOffers,
      savedJourneyIdeaIds: savedJourneyIdeaIds ?? this.savedJourneyIdeaIds,
      mudikJourneyStarted: mudikJourneyStarted ?? this.mudikJourneyStarted,
      engagementEvents: engagementEvents ?? this.engagementEvents,
      dailyEngagement: dailyEngagement ?? this.dailyEngagement,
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
      completedRailAdventureMissionIds:
          completedRailAdventureMissionIds ??
          this.completedRailAdventureMissionIds,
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
      railRushTutorialSeen: railRushTutorialSeen ?? this.railRushTutorialSeen,
    );
  }
}

class DemoController extends Notifier<DemoState> {
  Future<void> _demoPersistQueue = Future<void>.value();
  Future<void> _railRushPersistQueue = Future<void>.value();

  @override
  DemoState build() => DemoState.initial(
    progress: ref.watch(initialRailRushProgressProvider),
    persisted: ref.watch(initialDemoPersistedStateProvider),
  );

  void _persistDemo() {
    final snapshot = state.persistedState;
    final store = ref.read(demoProgressStoreProvider);
    _demoPersistQueue = _demoPersistQueue.then((_) => store.save(snapshot));
    unawaited(_demoPersistQueue);
  }

  void _recordEvent(String name) {
    if (state.engagementEvents.any((event) => event.name == name)) return;
    final events = [
      ...state.engagementEvents,
      EngagementEvent(
        name: name,
        timestampLocal: DateTime.now().toIso8601String(),
      ),
    ];
    state = state.copyWith(engagementEvents: events);
  }

  bool _completeDailyMission(DailyMissionAction action, {DateTime? now}) {
    final before = state.dailyEngagement;
    final updated = DailyEngagementRules.completeMission(
      before,
      action,
      now: now ?? DateTime.now(),
      lifecycle: state.journeyLifecycle,
    );
    final newlyCompleted =
        !before.completedMissionActions.contains(action) &&
        updated.completedMissionActions.contains(action);
    if (!identical(updated, before)) {
      state = state.copyWith(dailyEngagement: updated);
    }
    if (newlyCompleted) {
      _recordEvent(EngagementEventNames.dailyMissionCompleted);
    }
    return newlyCompleted;
  }

  void _persistRailRush() {
    final snapshot = state.railRushProgress;
    final store = ref.read(railRushProgressStoreProvider);
    _railRushPersistQueue = _railRushPersistQueue.then(
      (_) => store.save(snapshot),
    );
    unawaited(_railRushPersistQueue);
  }

  void completeJourney() {
    if (state.isJourneyComplete) return;
    var wallet = state.loyaltyWallet.unlockReward('free-meal-voucher');
    final updatedDistance = state.distanceKm + state.journey.distanceRewardKm;
    if (updatedDistance >= 500) {
      wallet = wallet.unlockReward('priority-boarding');
    }
    state = state.copyWith(
      journeyStatus: JourneyStatus.completed,
      journeyLifecycle: JourneyLifecycle.completed,
      distanceKm: updatedDistance,
      loyaltyWallet: wallet,
    );
    _recordEvent(EngagementEventNames.achievementUnlocked);
    _persistDemo();
  }

  void creditRailPoints({
    required String id,
    required String title,
    required int points,
    required String sourceLabel,
  }) {
    state = state.copyWith(
      loyaltyWallet: state.loyaltyWallet.creditOnce(
        id: id,
        title: title,
        points: points,
        sourceLabel: sourceLabel,
      ),
    );
    _persistDemo();
  }

  void unlockReward(String id) {
    state = state.copyWith(loyaltyWallet: state.loyaltyWallet.unlockReward(id));
    _persistDemo();
  }

  void addPartnerOfferToJourney(String id) {
    var changed = false;
    final offers = state.partnerOffers
        .map((offer) {
          if (offer.id != id || offer.status == PartnerOfferStatus.added) {
            return offer;
          }
          changed = true;
          return offer.copyWith(status: PartnerOfferStatus.added);
        })
        .toList(growable: false);
    if (changed) {
      state = state.copyWith(partnerOffers: offers);
      _recordEvent(EngagementEventNames.partnerOfferAdded);
      _persistDemo();
    }
  }

  void saveNextJourneyIdea(String id) {
    if (id != bandungJourneyIdea.id || state.savedJourneyIdeaIds.contains(id)) {
      return;
    }
    state = state.copyWith(
      savedJourneyIdeaIds: {...state.savedJourneyIdeaIds, id},
    );
    _completeDailyMission(DailyMissionAction.saveNextJourney);
    _recordEvent(EngagementEventNames.nextJourneySaved);
    _persistDemo();
  }

  void startMudikJourney() {
    if (state.mudikJourneyStarted) return;
    state = state.copyWith(mudikJourneyStarted: true);
    _persistDemo();
  }

  RewardActionResult redeemReward(String id) {
    final reward = state.loyaltyWallet.rewardById(id);
    if (reward == null) return RewardActionResult.notFound;
    if (reward.status == RewardStatus.locked) return RewardActionResult.locked;
    if (reward.status == RewardStatus.redeemed) {
      return RewardActionResult.alreadyRedeemed;
    }
    state = state.copyWith(loyaltyWallet: state.loyaltyWallet.redeemReward(id));
    _recordEvent(EngagementEventNames.rewardRedeemed);
    _persistDemo();
    return RewardActionResult.success;
  }

  void recordRewardViewed() {
    _completeDailyMission(DailyMissionAction.viewRewards);
    _recordEvent(EngagementEventNames.rewardViewed);
    _persistDemo();
  }

  void recordStationGuideOpened() {
    _completeDailyMission(DailyMissionAction.openStationGuide);
    _recordEvent(EngagementEventNames.stationGuideOpened);
    _persistDemo();
  }

  void initializeDailyEngagement(DateTime now) {
    final current = state.dailyEngagement;
    final updated = DailyEngagementRules.initialize(
      current,
      now: now,
      lifecycle: state.journeyLifecycle,
    );
    if (identical(updated, current)) return;
    state = state.copyWith(dailyEngagement: updated);
    _persistDemo();
  }

  DailyCheckInResult claimDailyCheckIn(DateTime now) {
    final result = DailyEngagementRules.claim(
      state.dailyEngagement,
      now: now,
      lifecycle: state.journeyLifecycle,
    );
    var wallet = state.loyaltyWallet;
    if (result.rewardPoints > 0) {
      final date = DailyEngagementRules.dateKey(now);
      wallet = wallet.creditOnce(
        id: 'daily-check-in-$date',
        title: 'Streak hari ke-${result.progress.cycleDay}',
        points: result.rewardPoints,
        sourceLabel: 'Paspor Harian',
      );
    }
    state = state.copyWith(
      dailyEngagement: result.progress,
      loyaltyWallet: wallet,
    );
    if (!result.alreadyCheckedIn) {
      _recordEvent(EngagementEventNames.dailyCheckInClaimed);
    }
    _persistDemo();
    return result;
  }

  void recordDailyMissionAction(DailyMissionAction action, {DateTime? now}) {
    _completeDailyMission(action, now: now);
    _persistDemo();
  }

  void recordLokoOpened(AssistantEntryContext source) {
    _completeDailyMission(DailyMissionAction.askLoko);
    final eventName = switch (source) {
      AssistantEntryContext.home => EngagementEventNames.lokoOpenedHome,
      AssistantEntryContext.tickets => EngagementEventNames.lokoOpenedTickets,
      AssistantEntryContext.liveJourney =>
        EngagementEventNames.lokoOpenedLiveJourney,
      AssistantEntryContext.jelajah => EngagementEventNames.lokoOpenedJelajah,
    };
    _recordEvent(eventName);
    _persistDemo();
  }

  void recordTicketOpened() {
    _completeDailyMission(DailyMissionAction.openTicket);
    _recordEvent(EngagementEventNames.ticketViewed);
    _persistDemo();
  }

  void recordAccountViewed() {
    _recordEvent(EngagementEventNames.accountViewed);
    _persistDemo();
  }

  void recordReferralCodeCopied() {
    _recordEvent(EngagementEventNames.referralCodeCopied);
    _persistDemo();
  }

  void recordAssistantRecommendationViewed() {
    _recordEvent(EngagementEventNames.assistantRecommendationViewed);
    _persistDemo();
  }

  void activateSmartJourney(SmartJourneyPreferences preferences) {
    state = state.copyWith(
      journeyLifecycle: state.isJourneyComplete
          ? JourneyLifecycle.completed
          : JourneyLifecycle.active,
      smartJourneyPreferences: preferences,
      arrivalReminderEnabled: preferences.arrivalReminder,
    );
    _recordEvent(EngagementEventNames.smartJourneyActivated);
    _persistDemo();
  }

  void updateJourneyPreferences(SmartJourneyPreferences preferences) {
    activateSmartJourney(preferences);
  }

  void toggleArrivalReminder() {
    final enabled = !state.arrivalReminderEnabled;
    state = state.copyWith(
      arrivalReminderEnabled: enabled,
      smartJourneyPreferences: state.smartJourneyPreferences.copyWith(
        arrivalReminder: enabled,
      ),
    );
    _persistDemo();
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
            text: MockAssistant.responseFor(
              prompt,
              preferences: state.smartJourneyPreferences,
            ),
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
    _completeDailyMission(DailyMissionAction.playGame);
    _persistDemo();
  }

  void selectRailAdventureSkin(String id) {
    if (!railAdventureSkins.any((skin) => skin.id == id)) return;
    if (!state.unlockedRailAdventureSkinIds.contains(id)) return;
    state = state.copyWith(selectedRailAdventureSkinId: id);
    _persistDemo();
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
    _persistDemo();
    return RailAdventurePurchaseResult.purchased;
  }

  bool completeRailAdventureMission(String id) {
    final matching = railAdventureMissions.where((mission) => mission.id == id);
    if (matching.isEmpty ||
        state.completedRailAdventureMissionIds.contains(id)) {
      return false;
    }
    final mission = matching.first;
    state = state.copyWith(
      railAdventureCoins: state.railAdventureCoins + mission.rewardCoins,
      completedRailAdventureMissionIds: {
        ...state.completedRailAdventureMissionIds,
        id,
      },
    );
    _persistDemo();
    return true;
  }

  void completePuzzleJalur() {
    if (state.puzzleJalurCompleted) return;
    final wallet = state.loyaltyWallet.creditOnce(
      id: 'rail-rush-completion',
      title: 'Rail Rush selesai',
      points: 50,
      sourceLabel: 'Rail Rush',
    );
    state = state.copyWith(
      puzzleJalurCompleted: true,
      jelajahGamePoints: state.jelajahGamePoints + 50,
      loyaltyWallet: wallet,
    );
    _completeDailyMission(DailyMissionAction.playGame);
    _persistDemo();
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
      _completeDailyMission(DailyMissionAction.playGame);
      _persistRailRush();
      _persistDemo();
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
    _completeDailyMission(DailyMissionAction.playGame);
    if (levelId == 5) completePuzzleJalur();
    _persistRailRush();
    _persistDemo();
  }

  void advanceRailRushAttempt(int levelId) {
    if (levelId < 1 || levelId > 5) return;
    final attempts = Map<int, int>.of(state.railRushAttempts);
    attempts[levelId] = (attempts[levelId] ?? 0) + 1;
    state = state.copyWith(railRushAttempts: attempts);
    _persistRailRush();
    _persistDemo();
  }

  void setRailRushEffectsEnabled(bool enabled) {
    state = state.copyWith(railRushEffectsEnabled: enabled);
    _persistRailRush();
    _persistDemo();
  }

  void markRailRushTutorialSeen() {
    if (state.railRushTutorialSeen) return;
    state = state.copyWith(railRushTutorialSeen: true);
    _persistRailRush();
    _persistDemo();
  }

  Future<void> resetDemo() async {
    state = DemoState.initial();
    final railRushStore = ref.read(railRushProgressStoreProvider);
    final demoStore = ref.read(demoProgressStoreProvider);
    _railRushPersistQueue = _railRushPersistQueue.then(
      (_) => railRushStore.clear(),
    );
    _demoPersistQueue = _demoPersistQueue.then((_) => demoStore.clear());
    await Future.wait([_railRushPersistQueue, _demoPersistQueue]);
  }

  Future<void> flushPersistence() async {
    await Future.wait([_railRushPersistQueue, _demoPersistQueue]);
  }
}

final initialRailRushProgressProvider = Provider<RailRushProgress>(
  (_) => const RailRushProgress(),
);

final initialDemoPersistedStateProvider = Provider<DemoPersistedState?>(
  (_) => null,
);

final railRushProgressStoreProvider = Provider<RailRushProgressStore>(
  (_) => RailRushProgressStore(),
);

final demoProgressStoreProvider = Provider<DemoProgressStore>(
  (_) => SharedPreferencesDemoProgressStore(),
);

final demoControllerProvider = NotifierProvider<DemoController, DemoState>(
  DemoController.new,
);
