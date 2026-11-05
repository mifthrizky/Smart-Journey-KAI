import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/data/models/engagement.dart';
import 'package:jelajah_nusantara/data/models/loyalty_wallet.dart';
import 'package:jelajah_nusantara/data/models/smart_journey.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/data/rail_rush_progress_store.dart';
import 'package:jelajah_nusantara/features/puzzle_jalur/domain/rail_rush_progress.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  test('product snapshot survives JSON round-trip and cold start', () async {
    final store = MemoryDemoProgressStore();
    final container = ProviderContainer(
      overrides: [demoProgressStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(demoControllerProvider.notifier);

    controller.activateSmartJourney(
      const SmartJourneyPreferences(
        culinary: false,
        cultureAndDestinations: true,
        calmTravel: true,
        arrivalReminder: true,
      ),
    );
    controller.completeJourney();
    controller.recordTrainRunnerRun(score: 4200, tickets: 35);
    controller.completeRailAdventureMission('jakarta_explorer');
    controller.addPartnerOfferToJourney(railFoodJourneyOffer.id);
    controller.saveNextJourneyIdea(bandungJourneyIdea.id);
    controller.startMudikJourney();
    controller.completePuzzleJalur();
    expect(
      controller.redeemReward('free-meal-voucher'),
      RewardActionResult.success,
    );
    controller.recordAssistantRecommendationViewed();
    controller.recordStationGuideOpened();
    controller.recordRewardViewed();
    await controller.flushPersistence();

    final saved = store.value;
    expect(saved, isNotNull);
    final decoded = DemoPersistedState.fromJson(
      jsonDecode(jsonEncode(saved!.toJson())),
    );
    final restarted = ProviderContainer(
      overrides: [
        initialDemoPersistedStateProvider.overrideWithValue(decoded),
        demoProgressStoreProvider.overrideWithValue(MemoryDemoProgressStore()),
      ],
    );
    addTearDown(restarted.dispose);
    final state = restarted.read(demoControllerProvider);

    expect(state.journeyLifecycle, JourneyLifecycle.completed);
    expect(state.distanceKm, 942);
    expect(state.arrivalReminderEnabled, isTrue);
    expect(state.smartJourneyPreferences.calmTravel, isTrue);
    expect(state.railPoints, 1300);
    expect(state.railAdventureCoins, 40);
    expect(state.trainRunnerBestScore, 4200);
    expect(state.trainRunnerBestCoins, 35);
    expect(
      state.completedRailAdventureMissionIds,
      contains('jakarta_explorer'),
    );
    expect(state.puzzleJalurCompleted, isTrue);
    expect(state.mudikJourneyStarted, isTrue);
    expect(state.savedJourneyIdeaIds, contains(bandungJourneyIdea.id));
    expect(
      state.partnerOfferById(railFoodJourneyOffer.id)?.status,
      PartnerOfferStatus.added,
    );
    expect(
      state.loyaltyWallet.rewardById('free-meal-voucher')?.status,
      RewardStatus.redeemed,
    );
    expect(
      state.engagementEvents.map((event) => event.name),
      containsAll([
        EngagementEventNames.smartJourneyActivated,
        EngagementEventNames.achievementUnlocked,
        EngagementEventNames.partnerOfferAdded,
        EngagementEventNames.rewardRedeemed,
        EngagementEventNames.nextJourneySaved,
      ]),
    );
  });

  test(
    'legacy Rail Rush progress migrates when product snapshot is absent',
    () {
      const legacy = RailRushProgress(
        highestUnlockedLevel: 5,
        completedLevelIds: {1, 2, 3, 4, 5},
        campaignCompleted: true,
        badgeUnlocked: true,
      );

      final state = DemoState.initial(progress: legacy);

      expect(state.puzzleJalurCompleted, isTrue);
      expect(state.railRushHighestUnlockedLevel, 5);
      expect(state.railRushBadgeUnlocked, isTrue);
      expect(state.railPoints, 1300);
    },
  );

  test('partial or invalid snapshot uses bounded safe defaults', () {
    final partial = DemoPersistedState.fromJson({
      'journeyLifecycle': 'completed',
      'distanceKm': -20,
      'wallet': {'balance': -100},
      'railAdventure': {'coins': -4, 'selectedSkinId': 'pelopor'},
      'engagementEvents': [
        {
          'name': 'station_guide_opened',
          'timestampLocal': '2026-10-21T07:00:00.000',
        },
        {'bad': true},
      ],
    });

    expect(partial.journeyLifecycle, JourneyLifecycle.completed);
    expect(partial.distanceKm, 0);
    expect(partial.loyaltyWallet.balance, 0);
    expect(partial.railAdventureCoins, 0);
    expect(partial.engagementEvents, hasLength(1));
    expect(() => DemoPersistedState.fromJson('broken'), throwsFormatException);
  });

  test('version 3 bestTickets migrates to canonical best coin value', () {
    final legacy = DemoPersistedState.fromJson({
      'version': 3,
      'railAdventure': {'bestScore': 4100, 'bestTickets': 27, 'coins': 12},
    });

    expect(legacy.trainRunnerBestTickets, 27);
    expect(legacy.toJson()['version'], 4);
    final railAdventure = legacy.toJson()['railAdventure']! as Map;
    expect(railAdventure['bestCoins'], 27);
    expect(railAdventure.containsKey('bestTickets'), isFalse);
  });

  test(
    'event journal is unique and reset clears product persistence',
    () async {
      final store = MemoryDemoProgressStore();
      final railRushStore = _MemoryRailRushProgressStore(
        const RailRushProgress(highestUnlockedLevel: 4),
      );
      final container = ProviderContainer(
        overrides: [
          demoProgressStoreProvider.overrideWithValue(store),
          railRushProgressStoreProvider.overrideWithValue(railRushStore),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.recordStationGuideOpened();
      controller.recordStationGuideOpened();
      expect(
        container
            .read(demoControllerProvider)
            .engagementEvents
            .where(
              (event) => event.name == EngagementEventNames.stationGuideOpened,
            ),
        hasLength(1),
      );
      await controller.flushPersistence();
      expect(store.value, isNotNull);

      await controller.resetDemo();

      expect(store.value, isNull);
      expect(railRushStore.value, isNull);
      expect(container.read(demoControllerProvider).distanceKm, 427);
      expect(container.read(demoControllerProvider).engagementEvents, isEmpty);
    },
  );
}

class _MemoryRailRushProgressStore extends RailRushProgressStore {
  _MemoryRailRushProgressStore(this.value);

  RailRushProgress? value;

  @override
  Future<RailRushProgress> load() async => value ?? const RailRushProgress();

  @override
  Future<void> save(RailRushProgress progress) async => value = progress;

  @override
  Future<void> clear() async => value = null;
}
