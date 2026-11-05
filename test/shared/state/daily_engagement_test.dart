import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/data/models/daily_engagement.dart';
import 'package:jelajah_nusantara/data/models/smart_journey.dart';
import 'package:jelajah_nusantara/shared/state/demo_persistence.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  test(
    'daily check-in continues, rewards milestones, and resets after gap',
    () {
      var progress = const DailyEngagementProgress();
      const lifecycle = JourneyLifecycle.active;
      for (var day = 1; day <= 7; day++) {
        final result = DailyEngagementRules.claim(
          progress,
          now: DateTime(2026, 10, day),
          lifecycle: lifecycle,
        );
        progress = result.progress;
        expect(progress.streak, day);
        expect(
          result.rewardPoints,
          day == 3
              ? 10
              : day == 7
              ? 25
              : 0,
        );
      }

      final repeated = DailyEngagementRules.claim(
        progress,
        now: DateTime(2026, 10, 7, 22),
        lifecycle: lifecycle,
      );
      expect(repeated.alreadyCheckedIn, isTrue);
      expect(repeated.progress.streak, 7);
      expect(repeated.rewardPoints, 0);

      final reset = DailyEngagementRules.claim(
        progress,
        now: DateTime(2026, 10, 9),
        lifecycle: lifecycle,
      );
      expect(reset.progress.streak, 1);
      expect(reset.progress.cycleDay, 1);
    },
  );

  test(
    'mission assignment follows lifecycle and remains stable for the day',
    () {
      final active = DailyEngagementRules.initialize(
        const DailyEngagementProgress(),
        now: DateTime(2026, 10, 25),
        lifecycle: JourneyLifecycle.active,
      );
      expect(active.assignedMissionActions, const [
        DailyMissionAction.openTicket,
        DailyMissionAction.askLoko,
        DailyMissionAction.openStationGuide,
      ]);

      final unchanged = DailyEngagementRules.initialize(
        active,
        now: DateTime(2026, 10, 25, 20),
        lifecycle: JourneyLifecycle.completed,
      );
      expect(identical(active, unchanged), isTrue);

      final nextDay = DailyEngagementRules.initialize(
        active,
        now: DateTime(2026, 10, 26),
        lifecycle: JourneyLifecycle.completed,
      );
      expect(nextDay.assignedMissionActions, const [
        DailyMissionAction.viewRewards,
        DailyMissionAction.saveNextJourney,
        DailyMissionAction.playGame,
      ]);
    },
  );

  test(
    'controller credits milestone points once and persists progress',
    () async {
      final store = MemoryDemoProgressStore();
      final container = ProviderContainer(
        overrides: [demoProgressStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);
      final openingPoints = container.read(demoControllerProvider).railPoints;

      controller.claimDailyCheckIn(DateTime(2026, 10, 23));
      controller.claimDailyCheckIn(DateTime(2026, 10, 24));
      final milestone = controller.claimDailyCheckIn(DateTime(2026, 10, 25));
      final repeated = controller.claimDailyCheckIn(DateTime(2026, 10, 25, 19));
      await controller.flushPersistence();

      expect(milestone.rewardPoints, 10);
      expect(repeated.alreadyCheckedIn, isTrue);
      expect(
        container.read(demoControllerProvider).railPoints,
        openingPoints + 10,
      );
      expect(store.value?.dailyEngagement.streak, 3);
      expect(
        store.value?.loyaltyWallet.transactions
            .where((entry) => entry.id == 'daily-check-in-2026-10-25')
            .length,
        1,
      );
    },
  );

  test('daily progress JSON keeps safe bounded values', () {
    final decoded = DailyEngagementProgress.fromJson({
      'lastCheckInDate': '2026-10-25',
      'streak': -4,
      'missionDate': '2026-10-25',
      'assignedMissionActions': ['openTicket', 'askLoko', 'unknown'],
      'completedMissionActions': ['openTicket', 'playGame'],
    });

    expect(decoded.streak, 0);
    expect(decoded.assignedMissionActions, [
      DailyMissionAction.openTicket,
      DailyMissionAction.askLoko,
    ]);
    expect(decoded.completedMissionActions, {DailyMissionAction.openTicket});
  });
}
