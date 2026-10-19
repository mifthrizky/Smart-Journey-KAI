enum AchievementStatus { locked, inProgress, earned }

class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    this.targetKm,
    this.rewardLabel,
  });

  final String id;
  final String name;
  final String description;
  final AchievementStatus status;
  final int? targetKm;
  final String? rewardLabel;
}

class Reward {
  const Reward({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}
