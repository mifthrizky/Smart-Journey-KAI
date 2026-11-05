import 'smart_journey.dart';

enum AssistantEntryContext { home, tickets, liveJourney, jelajah }

enum JelajahSection { today, explore, collection }

enum DailyMissionAction {
  openTicket,
  askLoko,
  openStationGuide,
  viewRewards,
  saveNextJourney,
  playGame,
}

class DailyEngagementProgress {
  const DailyEngagementProgress({
    this.lastCheckInDate,
    this.streak = 0,
    this.missionDate,
    this.assignedMissionActions = const <DailyMissionAction>[],
    this.completedMissionActions = const <DailyMissionAction>{},
  });

  final String? lastCheckInDate;
  final int streak;
  final String? missionDate;
  final List<DailyMissionAction> assignedMissionActions;
  final Set<DailyMissionAction> completedMissionActions;

  bool isCheckedInOn(DateTime date) =>
      lastCheckInDate == DailyEngagementRules.dateKey(date);

  int get cycleDay => streak == 0 ? 0 : ((streak - 1) % 7) + 1;

  bool get allMissionsComplete =>
      assignedMissionActions.isNotEmpty &&
      assignedMissionActions.every(completedMissionActions.contains);

  DailyEngagementProgress copyWith({
    String? lastCheckInDate,
    bool clearLastCheckInDate = false,
    int? streak,
    String? missionDate,
    bool clearMissionDate = false,
    List<DailyMissionAction>? assignedMissionActions,
    Set<DailyMissionAction>? completedMissionActions,
  }) => DailyEngagementProgress(
    lastCheckInDate: clearLastCheckInDate
        ? null
        : lastCheckInDate ?? this.lastCheckInDate,
    streak: streak ?? this.streak,
    missionDate: clearMissionDate ? null : missionDate ?? this.missionDate,
    assignedMissionActions:
        assignedMissionActions ?? this.assignedMissionActions,
    completedMissionActions:
        completedMissionActions ?? this.completedMissionActions,
  );

  Map<String, Object?> toJson() => {
    'lastCheckInDate': lastCheckInDate,
    'streak': streak,
    'missionDate': missionDate,
    'assignedMissionActions': assignedMissionActions
        .map((action) => action.name)
        .toList(),
    'completedMissionActions': completedMissionActions
        .map((action) => action.name)
        .toList(),
  };

  factory DailyEngagementProgress.fromJson(Object? value) {
    if (value is! Map) return const DailyEngagementProgress();
    final actions = DailyMissionAction.values;
    DailyMissionAction? parseAction(Object? raw) {
      if (raw is! String) return null;
      for (final action in actions) {
        if (action.name == raw) return action;
      }
      return null;
    }

    final assigned = value['assignedMissionActions'] is List
        ? (value['assignedMissionActions'] as List)
              .map(parseAction)
              .whereType<DailyMissionAction>()
              .take(3)
              .toList(growable: false)
        : const <DailyMissionAction>[];
    final completed = value['completedMissionActions'] is List
        ? (value['completedMissionActions'] as List)
              .map(parseAction)
              .whereType<DailyMissionAction>()
              .toSet()
        : <DailyMissionAction>{};
    return DailyEngagementProgress(
      lastCheckInDate: value['lastCheckInDate'] is String
          ? value['lastCheckInDate'] as String
          : null,
      streak: value['streak'] is num
          ? (value['streak'] as num).toInt().clamp(0, 100000)
          : 0,
      missionDate: value['missionDate'] is String
          ? value['missionDate'] as String
          : null,
      assignedMissionActions: assigned,
      completedMissionActions: completed.intersection(assigned.toSet()),
    );
  }
}

class DailyCheckInResult {
  const DailyCheckInResult({
    required this.progress,
    required this.rewardPoints,
    required this.alreadyCheckedIn,
  });

  final DailyEngagementProgress progress;
  final int rewardPoints;
  final bool alreadyCheckedIn;
}

abstract final class DailyEngagementRules {
  static String dateKey(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  static DailyEngagementProgress initialize(
    DailyEngagementProgress current, {
    required DateTime now,
    required JourneyLifecycle lifecycle,
  }) {
    final today = dateKey(now);
    if (current.missionDate == today &&
        current.assignedMissionActions.length == 3) {
      return current;
    }
    final actions = lifecycle == JourneyLifecycle.completed
        ? const <DailyMissionAction>[
            DailyMissionAction.viewRewards,
            DailyMissionAction.saveNextJourney,
            DailyMissionAction.playGame,
          ]
        : const <DailyMissionAction>[
            DailyMissionAction.openTicket,
            DailyMissionAction.askLoko,
            DailyMissionAction.openStationGuide,
          ];
    return current.copyWith(
      missionDate: today,
      assignedMissionActions: actions,
      completedMissionActions: const <DailyMissionAction>{},
    );
  }

  static DailyCheckInResult claim(
    DailyEngagementProgress current, {
    required DateTime now,
    required JourneyLifecycle lifecycle,
  }) {
    final initialized = initialize(current, now: now, lifecycle: lifecycle);
    final today = dateKey(now);
    if (initialized.lastCheckInDate == today) {
      return DailyCheckInResult(
        progress: initialized,
        rewardPoints: 0,
        alreadyCheckedIn: true,
      );
    }

    final previous = _parseDateKey(initialized.lastCheckInDate);
    final currentDate = _parseDateKey(today)!;
    final continued =
        previous != null && currentDate.difference(previous).inDays == 1;
    final streak = continued ? initialized.streak + 1 : 1;
    final cycleDay = ((streak - 1) % 7) + 1;
    final rewardPoints = switch (cycleDay) {
      3 => 10,
      7 => 25,
      _ => 0,
    };
    return DailyCheckInResult(
      progress: initialized.copyWith(lastCheckInDate: today, streak: streak),
      rewardPoints: rewardPoints,
      alreadyCheckedIn: false,
    );
  }

  static DailyEngagementProgress completeMission(
    DailyEngagementProgress current,
    DailyMissionAction action, {
    required DateTime now,
    required JourneyLifecycle lifecycle,
  }) {
    final initialized = initialize(current, now: now, lifecycle: lifecycle);
    if (!initialized.assignedMissionActions.contains(action) ||
        initialized.completedMissionActions.contains(action)) {
      return initialized;
    }
    return initialized.copyWith(
      completedMissionActions: {...initialized.completedMissionActions, action},
    );
  }

  static DateTime? _parseDateKey(String? value) {
    if (value == null) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }
}
