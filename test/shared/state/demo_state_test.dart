import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/data/models/journey.dart';
import 'package:jelajah_nusantara/shared/state/demo_state.dart';

void main() {
  group('DemoController', () {
    test('starts with the documented journey state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(demoControllerProvider);

      expect(state.distanceKm, 427);
      expect(state.journeyStatus, JourneyStatus.inProgress);
      expect(state.isYogyakartaExplorerUnlocked, isFalse);
      expect(state.isFreeMealVoucherUnlocked, isFalse);
      expect(state.areGamesAvailable, isTrue);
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
