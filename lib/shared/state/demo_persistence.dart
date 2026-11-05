import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/daily_engagement.dart';
import '../../data/models/loyalty_wallet.dart';
import '../../data/models/smart_journey.dart';
import '../../features/puzzle_jalur/domain/rail_rush_progress.dart';

class EngagementEvent {
  const EngagementEvent({required this.name, required this.timestampLocal});

  final String name;
  final String timestampLocal;

  Map<String, Object?> toJson() => {
    'name': name,
    'timestampLocal': timestampLocal,
  };

  factory EngagementEvent.fromJson(Object? value) {
    if (value is! Map || value['name'] is! String) {
      return const EngagementEvent(name: 'unknown', timestampLocal: '');
    }
    return EngagementEvent(
      name: value['name'] as String,
      timestampLocal: value['timestampLocal'] is String
          ? value['timestampLocal'] as String
          : value['timestampUtc'] is String
          ? value['timestampUtc'] as String
          : '',
    );
  }
}

abstract final class EngagementEventNames {
  static const smartJourneyActivated = 'smart_journey_activated';
  static const assistantRecommendationViewed =
      'assistant_recommendation_viewed';
  static const stationGuideOpened = 'station_guide_opened';
  static const partnerOfferAdded = 'partner_offer_added';
  static const achievementUnlocked = 'achievement_unlocked';
  static const rewardViewed = 'reward_viewed';
  static const rewardRedeemed = 'reward_redeemed';
  static const nextJourneySaved = 'next_journey_saved';
  static const ticketViewed = 'ticket_viewed';
  static const dailyCheckInClaimed = 'daily_check_in_claimed';
  static const dailyMissionCompleted = 'daily_mission_completed';
  static const accountViewed = 'account_viewed';
  static const referralCodeCopied = 'referral_code_copied';
  static const lokoOpenedHome = 'loko_opened_home';
  static const lokoOpenedTickets = 'loko_opened_tickets';
  static const lokoOpenedLiveJourney = 'loko_opened_live_journey';
  static const lokoOpenedJelajah = 'loko_opened_jelajah';
}

class DemoPersistedState {
  const DemoPersistedState({
    required this.journeyLifecycle,
    required this.distanceKm,
    required this.preferences,
    required this.loyaltyWallet,
    required this.trainRunnerBestScore,
    required this.trainRunnerBestTickets,
    required this.trainRunnerCompleted,
    required this.selectedRailAdventureSkinId,
    required this.railAdventureCoins,
    required this.unlockedRailAdventureSkinIds,
    required this.completedRailAdventureMissionIds,
    required this.railRushProgress,
    required this.addedPartnerOfferIds,
    required this.savedJourneyIdeaIds,
    required this.mudikJourneyStarted,
    required this.engagementEvents,
    required this.dailyEngagement,
  });

  final JourneyLifecycle journeyLifecycle;
  final int distanceKm;
  final SmartJourneyPreferences preferences;
  final LoyaltyWallet loyaltyWallet;
  final int trainRunnerBestScore;
  final int trainRunnerBestTickets;
  final bool trainRunnerCompleted;
  final String selectedRailAdventureSkinId;
  final int railAdventureCoins;
  final Set<String> unlockedRailAdventureSkinIds;
  final Set<String> completedRailAdventureMissionIds;
  final RailRushProgress railRushProgress;
  final Set<String> addedPartnerOfferIds;
  final Set<String> savedJourneyIdeaIds;
  final bool mudikJourneyStarted;
  final List<EngagementEvent> engagementEvents;
  final DailyEngagementProgress dailyEngagement;

  Map<String, Object?> toJson() => {
    'version': 4,
    'journeyLifecycle': journeyLifecycle.name,
    'distanceKm': distanceKm,
    'preferences': {
      'culinary': preferences.culinary,
      'cultureAndDestinations': preferences.cultureAndDestinations,
      'calmTravel': preferences.calmTravel,
      'arrivalReminder': preferences.arrivalReminder,
    },
    'wallet': {
      'balance': loyaltyWallet.balance,
      'rewardStatuses': {
        for (final reward in loyaltyWallet.rewards)
          reward.id: reward.status.name,
      },
      'transactions': loyaltyWallet.transactions
          .map(
            (entry) => {
              'id': entry.id,
              'title': entry.title,
              'points': entry.points,
              'sourceLabel': entry.sourceLabel,
            },
          )
          .toList(),
    },
    'railAdventure': {
      'bestScore': trainRunnerBestScore,
      'bestCoins': trainRunnerBestTickets,
      'completed': trainRunnerCompleted,
      'selectedSkinId': selectedRailAdventureSkinId,
      'coins': railAdventureCoins,
      'unlockedSkinIds': unlockedRailAdventureSkinIds.toList(),
      'completedMissionIds': completedRailAdventureMissionIds.toList(),
    },
    'railRush': railRushProgress.toJson(),
    'addedPartnerOfferIds': addedPartnerOfferIds.toList(),
    'savedJourneyIdeaIds': savedJourneyIdeaIds.toList(),
    'mudikJourneyStarted': mudikJourneyStarted,
    'dailyEngagement': dailyEngagement.toJson(),
    'engagementEvents': engagementEvents
        .map((event) => event.toJson())
        .toList(),
  };

  factory DemoPersistedState.fromJson(
    Object? value, {
    RailRushProgress railRushFallback = const RailRushProgress(),
  }) {
    if (value is! Map) {
      throw const FormatException('Product progress must be a JSON object.');
    }
    final lifecycleName = value['journeyLifecycle'];
    final lifecycle = JourneyLifecycle.values.firstWhere(
      (item) => item.name == lifecycleName,
      orElse: () => JourneyLifecycle.active,
    );
    final preferencesMap = _map(value['preferences']);
    final walletMap = _map(value['wallet']);
    final railAdventureMap = _map(value['railAdventure']);
    final initialWallet = LoyaltyWallet.initial(openingBalance: 1250);
    final rewardStatuses = _map(walletMap['rewardStatuses']);
    final rewards = initialWallet.rewards
        .map((reward) {
          final statusName = rewardStatuses[reward.id];
          final status = RewardStatus.values.firstWhere(
            (item) => item.name == statusName,
            orElse: () => reward.status,
          );
          return reward.copyWith(status: status);
        })
        .toList(growable: false);
    final transactions = _list(walletMap['transactions'])
        .map(_map)
        .where((entry) => entry['id'] is String && entry['points'] is num)
        .map(
          (entry) => RailPointTransaction(
            id: entry['id'] as String,
            title: entry['title'] is String
                ? entry['title'] as String
                : 'Poin Rail',
            points: (entry['points'] as num).toInt(),
            sourceLabel: entry['sourceLabel'] is String
                ? entry['sourceLabel'] as String
                : 'Jelajah Nusantara',
          ),
        )
        .toList(growable: false);
    final railRushRaw = value['railRush'];
    final events = _list(value['engagementEvents'])
        .map(EngagementEvent.fromJson)
        .where((event) => event.name != 'unknown')
        .take(100)
        .toList(growable: false);

    return DemoPersistedState(
      journeyLifecycle: lifecycle,
      distanceKm: _integer(value['distanceKm'], 427).clamp(0, 1000000),
      preferences: SmartJourneyPreferences(
        culinary: _flag(preferencesMap['culinary'], true),
        cultureAndDestinations: _flag(
          preferencesMap['cultureAndDestinations'],
          true,
        ),
        calmTravel: _flag(preferencesMap['calmTravel'], false),
        arrivalReminder: _flag(preferencesMap['arrivalReminder'], false),
      ),
      loyaltyWallet: LoyaltyWallet(
        balance: _integer(walletMap['balance'], 1250).clamp(0, 100000000),
        rewards: rewards,
        transactions: transactions,
      ),
      trainRunnerBestScore: _integer(
        railAdventureMap['bestScore'],
        0,
      ).clamp(0, 100000000),
      trainRunnerBestTickets: _integer(
        railAdventureMap['bestCoins'] ?? railAdventureMap['bestTickets'],
        0,
      ).clamp(0, 100000000),
      trainRunnerCompleted: _flag(railAdventureMap['completed'], false),
      selectedRailAdventureSkinId: railAdventureMap['selectedSkinId'] is String
          ? railAdventureMap['selectedSkinId'] as String
          : 'pelopor',
      railAdventureCoins: _integer(
        railAdventureMap['coins'],
        0,
      ).clamp(0, 100000000),
      unlockedRailAdventureSkinIds: {
        'pelopor',
        ..._stringSet(railAdventureMap['unlockedSkinIds']),
      },
      completedRailAdventureMissionIds: _stringSet(
        railAdventureMap['completedMissionIds'],
      ),
      railRushProgress: railRushRaw is Map
          ? RailRushProgress.fromJson(railRushRaw)
          : railRushFallback,
      addedPartnerOfferIds: _stringSet(value['addedPartnerOfferIds']),
      savedJourneyIdeaIds: _stringSet(value['savedJourneyIdeaIds']),
      mudikJourneyStarted: _flag(value['mudikJourneyStarted'], false),
      dailyEngagement: DailyEngagementProgress.fromJson(
        value['dailyEngagement'],
      ),
      engagementEvents: events,
    );
  }
}

abstract interface class DemoProgressStore {
  Future<DemoPersistedState?> load({
    RailRushProgress railRushFallback = const RailRushProgress(),
  });
  Future<void> save(DemoPersistedState progress);
  Future<void> clear();
}

class SharedPreferencesDemoProgressStore implements DemoProgressStore {
  SharedPreferencesDemoProgressStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences;

  static const key = 'jelajahNusantara.v2';
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _instance =>
      _preferences ??= SharedPreferencesAsync();

  @override
  Future<DemoPersistedState?> load({
    RailRushProgress railRushFallback = const RailRushProgress(),
  }) async {
    try {
      final encoded = await _instance.getString(key);
      if (encoded == null) return null;
      return DemoPersistedState.fromJson(
        jsonDecode(encoded),
        railRushFallback: railRushFallback,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(DemoPersistedState progress) async {
    try {
      await _instance.setString(key, jsonEncode(progress.toJson()));
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      await _instance.remove(key);
    } catch (_) {}
  }
}

class MemoryDemoProgressStore implements DemoProgressStore {
  DemoPersistedState? value;

  @override
  Future<DemoPersistedState?> load({
    RailRushProgress railRushFallback = const RailRushProgress(),
  }) async => value;

  @override
  Future<void> save(DemoPersistedState progress) async {
    value = progress;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

Map<Object?, Object?> _map(Object? value) =>
    value is Map ? value : const <Object?, Object?>{};
List<Object?> _list(Object? value) =>
    value is List ? value.cast<Object?>() : const [];
int _integer(Object? value, int fallback) =>
    value is num ? value.toInt() : fallback;
bool _flag(Object? value, bool fallback) => value is bool ? value : fallback;
Set<String> _stringSet(Object? value) => value is List
    ? value.whereType<String>().where((item) => item.isNotEmpty).toSet()
    : <String>{};
