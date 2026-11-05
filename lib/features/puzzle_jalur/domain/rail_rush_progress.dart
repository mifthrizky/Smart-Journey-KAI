class RailRushProgress {
  const RailRushProgress({
    this.highestUnlockedLevel = 1,
    this.completedLevelIds = const {},
    this.bestStars = const {},
    this.bestMoves = const {},
    this.bestScores = const {},
    this.cleanWinLevelIds = const {},
    this.badgeUnlocked = false,
    this.effectsEnabled = true,
    this.dailyStreak = 0,
    this.lastDailyDate,
    this.lastDailyScore = 0,
    this.lastLevel = 1,
    this.attempts = const {},
    this.campaignCompleted = false,
    this.tutorialSeen = false,
  });

  final int highestUnlockedLevel;
  final Set<int> completedLevelIds;
  final Map<int, int> bestStars;
  final Map<int, int> bestMoves;
  final Map<int, int> bestScores;
  final Set<int> cleanWinLevelIds;
  final bool badgeUnlocked;
  final bool effectsEnabled;
  final int dailyStreak;
  final String? lastDailyDate;
  final int lastDailyScore;
  final int lastLevel;
  final Map<int, int> attempts;
  final bool campaignCompleted;
  final bool tutorialSeen;

  int get totalStars => bestStars.values.fold(0, (sum, value) => sum + value);
  int get bestScore => bestScores.values.fold(0, (a, b) => a > b ? a : b);

  RailRushProgress copyWith({
    int? highestUnlockedLevel,
    Set<int>? completedLevelIds,
    Map<int, int>? bestStars,
    Map<int, int>? bestMoves,
    Map<int, int>? bestScores,
    Set<int>? cleanWinLevelIds,
    bool? badgeUnlocked,
    bool? effectsEnabled,
    int? dailyStreak,
    String? lastDailyDate,
    int? lastDailyScore,
    int? lastLevel,
    Map<int, int>? attempts,
    bool? campaignCompleted,
    bool? tutorialSeen,
  }) => RailRushProgress(
    highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
    completedLevelIds: completedLevelIds ?? this.completedLevelIds,
    bestStars: bestStars ?? this.bestStars,
    bestMoves: bestMoves ?? this.bestMoves,
    bestScores: bestScores ?? this.bestScores,
    cleanWinLevelIds: cleanWinLevelIds ?? this.cleanWinLevelIds,
    badgeUnlocked: badgeUnlocked ?? this.badgeUnlocked,
    effectsEnabled: effectsEnabled ?? this.effectsEnabled,
    dailyStreak: dailyStreak ?? this.dailyStreak,
    lastDailyDate: lastDailyDate ?? this.lastDailyDate,
    lastDailyScore: lastDailyScore ?? this.lastDailyScore,
    lastLevel: lastLevel ?? this.lastLevel,
    attempts: attempts ?? this.attempts,
    campaignCompleted: campaignCompleted ?? this.campaignCompleted,
    tutorialSeen: tutorialSeen ?? this.tutorialSeen,
  );

  Map<String, Object?> toJson() => {
    'version': 2,
    'highestUnlockedLevel': highestUnlockedLevel,
    'completedLevelIds': completedLevelIds.toList(),
    'bestStars': bestStars.map((key, value) => MapEntry('$key', value)),
    'bestMoves': bestMoves.map((key, value) => MapEntry('$key', value)),
    'bestScores': bestScores.map((key, value) => MapEntry('$key', value)),
    'cleanWinLevelIds': cleanWinLevelIds.toList(),
    'badgeUnlocked': badgeUnlocked,
    'effectsEnabled': effectsEnabled,
    'dailyStreak': dailyStreak,
    'lastDailyDate': lastDailyDate,
    'lastDailyScore': lastDailyScore,
    'lastLevel': lastLevel,
    'attempts': attempts.map((key, value) => MapEntry('$key', value)),
    'campaignCompleted': campaignCompleted,
    'tutorialSeen': tutorialSeen,
  };

  factory RailRushProgress.fromJson(Object? value) {
    if (value is! Map) return const RailRushProgress();
    int number(Object? raw, int fallback) =>
        raw is num ? raw.toInt() : fallback;
    bool flag(Object? raw, bool fallback) => raw is bool ? raw : fallback;
    Set<int> set(Object? raw) => raw is List
        ? raw.whereType<num>().map((item) => item.toInt()).toSet()
        : <int>{};
    Map<int, int> map(Object? raw) {
      if (raw is! Map) return <int, int>{};
      final result = <int, int>{};
      for (final entry in raw.entries) {
        final key = int.tryParse('${entry.key}');
        if (key != null && entry.value is num) {
          result[key] = (entry.value as num).toInt();
        }
      }
      return result;
    }

    return RailRushProgress(
      highestUnlockedLevel: number(
        value['highestUnlockedLevel'],
        1,
      ).clamp(1, 5),
      completedLevelIds: set(value['completedLevelIds']),
      bestStars: map(value['bestStars']),
      bestMoves: map(value['bestMoves']),
      bestScores: map(value['bestScores']),
      cleanWinLevelIds: set(value['cleanWinLevelIds']),
      badgeUnlocked: flag(value['badgeUnlocked'], false),
      effectsEnabled: flag(value['effectsEnabled'], true),
      dailyStreak: number(value['dailyStreak'], 0),
      lastDailyDate: value['lastDailyDate'] is String
          ? value['lastDailyDate'] as String
          : null,
      lastDailyScore: number(value['lastDailyScore'], 0),
      lastLevel: number(value['lastLevel'], 1).clamp(1, 5),
      attempts: map(value['attempts']),
      campaignCompleted: flag(value['campaignCompleted'], false),
      tutorialSeen: flag(value['tutorialSeen'], false),
    );
  }
}
