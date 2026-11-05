import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/data/models/journey.dart';
import 'package:jelajah_nusantara/data/models/engagement.dart';
import 'package:jelajah_nusantara/data/models/loyalty_wallet.dart';
import 'package:jelajah_nusantara/data/models/smart_journey.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  group('DemoController', () {
    test('starts with the documented journey state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(demoControllerProvider);

      expect(state.distanceKm, 427);
      expect(state.journeyStatus, JourneyStatus.inProgress);
      expect(state.journeyLifecycle, JourneyLifecycle.active);
      expect(state.smartJourneyPreferences.culinary, isTrue);
      expect(state.isYogyakartaExplorerUnlocked, isFalse);
      expect(state.isFreeMealVoucherUnlocked, isFalse);
      expect(state.railPoints, 1250);
      expect(state.railAdventureCoins, 0);
      expect(state.areGamesAvailable, isTrue);
    });

    test('Smart Journey replay updates context without resetting progress', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.completeJourney();
      final distanceBefore = container.read(demoControllerProvider).distanceKm;
      controller.activateSmartJourney(
        const SmartJourneyPreferences(
          culinary: false,
          cultureAndDestinations: true,
          calmTravel: true,
          arrivalReminder: true,
        ),
      );

      final state = container.read(demoControllerProvider);
      expect(state.journeyLifecycle, JourneyLifecycle.completed);
      expect(state.journeyStatus, JourneyStatus.completed);
      expect(state.distanceKm, distanceBefore);
      expect(state.smartJourneyPreferences.calmTravel, isTrue);
      expect(state.smartJourneyPreferences.culinary, isFalse);
      expect(state.arrivalReminderEnabled, isTrue);
    });

    test('arrival reminder stays synchronized with Smart Journey setup', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.toggleArrivalReminder();
      var state = container.read(demoControllerProvider);
      expect(state.arrivalReminderEnabled, isTrue);
      expect(state.smartJourneyPreferences.arrivalReminder, isTrue);

      controller.toggleArrivalReminder();
      state = container.read(demoControllerProvider);
      expect(state.arrivalReminderEnabled, isFalse);
      expect(state.smartJourneyPreferences.arrivalReminder, isFalse);
    });

    test('completion adds 515 KM and unlocks rewards exactly once', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.completeJourney();
      controller.completeJourney();

      final state = container.read(demoControllerProvider);
      expect(state.distanceKm, 942);
      expect(state.journeyStatus, JourneyStatus.completed);
      expect(state.isYogyakartaExplorerUnlocked, isTrue);
      expect(state.isFreeMealVoucherUnlocked, isTrue);
      expect(
        state.loyaltyWallet.rewardById('free-meal-voucher')?.status,
        RewardStatus.available,
      );
      expect(
        state.loyaltyWallet.rewardById('priority-boarding')?.status,
        RewardStatus.available,
      );
      expect(state.areGamesAvailable, isTrue);
    });

    test('assistant typing resolves to deterministic verified guidance', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);
      final initialCount = container
          .read(demoControllerProvider)
          .assistantMessages
          .length;

      final pendingId = controller.submitAssistantPrompt(
        'Kapan tiba di Purwokerto?',
      );

      var messages = container.read(demoControllerProvider).assistantMessages;
      expect(messages, hasLength(initialCount + 2));
      expect(messages.last.status.name, 'typing');

      controller.completeAssistantReply(
        messageId: pendingId!,
        prompt: 'Kapan tiba di Purwokerto?',
      );
      messages = container.read(demoControllerProvider).assistantMessages;
      expect(messages.last.status.name, 'delivered');
      expect(messages.last.text, contains('Access by KAI'));
      expect(messages.last.text, isNot(contains('14 menit')));
      expect(messages.last.text, isNot(contains('Platform 1')));
    });

    test('Train Runner result stores only the best local run', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.recordTrainRunnerRun(score: 3100, tickets: 41);
      controller.recordTrainRunnerRun(score: 2900, tickets: 38);

      final state = container.read(demoControllerProvider);
      expect(state.trainRunnerCompleted, isTrue);
      expect(state.trainRunnerBestScore, 3100);
      expect(state.trainRunnerBestTickets, 41);
      expect(state.trainRunnerBestCoins, 41);
    });

    test('Rail Adventure mission coin reward is idempotent', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      expect(
        controller.completeRailAdventureMission('jakarta_explorer'),
        isTrue,
      );
      expect(
        controller.completeRailAdventureMission('jakarta_explorer'),
        isFalse,
      );
      expect(controller.completeRailAdventureMission('unknown'), isFalse);

      final state = container.read(demoControllerProvider);
      expect(state.railAdventureCoins, 5);
      expect(state.completedRailAdventureMissionIds, {'jakarta_explorer'});
    });

    test('Puzzle Jalur reward can only be granted once', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.completePuzzleJalur();
      controller.completePuzzleJalur();

      final state = container.read(demoControllerProvider);
      expect(state.puzzleJalurCompleted, isTrue);
      expect(state.jelajahGamePoints, 50);
      expect(state.railPoints, 1300);
      expect(
        state.loyaltyWallet.transactions.where(
          (entry) => entry.id == 'rail-rush-completion',
        ),
        hasLength(1),
      );
    });

    test('reward redemption is guarded and idempotent', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      expect(
        controller.redeemReward('free-meal-voucher'),
        RewardActionResult.locked,
      );
      controller.completeJourney();
      expect(
        controller.redeemReward('free-meal-voucher'),
        RewardActionResult.success,
      );
      expect(
        controller.redeemReward('free-meal-voucher'),
        RewardActionResult.alreadyRedeemed,
      );
      expect(
        container
            .read(demoControllerProvider)
            .loyaltyWallet
            .rewardById('free-meal-voucher')
            ?.status,
        RewardStatus.redeemed,
      );
      expect(container.read(demoControllerProvider).railPoints, 1250);
    });

    test('partner offer and journey idea actions are idempotent', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.addPartnerOfferToJourney(railFoodJourneyOffer.id);
      controller.addPartnerOfferToJourney(railFoodJourneyOffer.id);
      controller.saveNextJourneyIdea(bandungJourneyIdea.id);
      controller.saveNextJourneyIdea(bandungJourneyIdea.id);

      final state = container.read(demoControllerProvider);
      expect(
        state.partnerOfferById(railFoodJourneyOffer.id)?.status,
        PartnerOfferStatus.added,
      );
      expect(state.savedJourneyIdeaIds, {bandungJourneyIdea.id});
    });

    test('Mudik Journey reflects completed objectives after activation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      controller.completeJourney();
      expect(container.read(demoControllerProvider).mudikJourneyProgress, 0);
      controller.startMudikJourney();
      controller.startMudikJourney();
      expect(container.read(demoControllerProvider).mudikJourneyProgress, 1);

      controller.recordTrainRunnerRun(score: 100, tickets: 1);
      expect(container.read(demoControllerProvider).mudikJourneyProgress, 2);
      controller.completePuzzleJalur();
      expect(container.read(demoControllerProvider).mudikJourneyProgress, 3);
    });

    test('Rail Adventure purchases skins with KM and coin requirements', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(demoControllerProvider.notifier);

      expect(
        container.read(demoControllerProvider).selectedRailAdventureSkinId,
        'pelopor',
      );
      controller.selectRailAdventureSkin('argo_swift');
      expect(
        container.read(demoControllerProvider).selectedRailAdventureSkinId,
        'pelopor',
      );
      expect(
        controller.purchaseRailAdventureSkin('argo_swift').name,
        'notEnoughKilometers',
      );

      controller.completeJourney();
      controller.recordTrainRunnerRun(score: 2500, tickets: 25);
      expect(
        controller.purchaseRailAdventureSkin('argo_swift').name,
        'purchased',
      );
      var state = container.read(demoControllerProvider);
      expect(state.selectedRailAdventureSkinId, 'argo_swift');
      expect(state.unlockedRailAdventureSkinIds, contains('argo_swift'));
      expect(state.railAdventureCoins, 5);

      expect(
        controller.purchaseRailAdventureSkin('argo_swift').name,
        'alreadyOwned',
      );
      state = container.read(demoControllerProvider);
      expect(state.railAdventureCoins, 5);
      controller.selectRailAdventureSkin('pelopor');
      expect(
        container.read(demoControllerProvider).selectedRailAdventureSkinId,
        'pelopor',
      );
    });
  });
}
