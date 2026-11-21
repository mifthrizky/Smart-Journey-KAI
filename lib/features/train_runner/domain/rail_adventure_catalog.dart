class RailAdventureSkin {
  const RailAdventureSkin({
    required this.id,
    required this.name,
    required this.inspiration,
    required this.distanceRequirementKm,
    required this.coinPrice,
    required this.assetPath,
  });

  final String id;
  final String name;
  final String inspiration;
  final int distanceRequirementKm;
  final int coinPrice;
  final String assetPath;
}

const railAdventureSkins = <RailAdventureSkin>[
  RailAdventureSkin(
    id: 'pelopor',
    name: 'Rail Clinic',
    inspiration: 'Lokomotif klinik dengan karakter ramah',
    distanceRequirementKm: 0,
    coinPrice: 0,
    assetPath: 'assets/images/games/train_runner/v3/skins/rail_clinic.webp',
  ),
  RailAdventureSkin(
    id: 'lintas_jawa',
    name: 'CC206 Vintage',
    inspiration: 'Nuansa heritage yang hangat dan klasik',
    distanceRequirementKm: 400,
    coinPrice: 10,
    assetPath: 'assets/images/games/train_runner/v3/skins/cc206_vintage.webp',
  ),
  RailAdventureSkin(
    id: 'argo_swift',
    name: 'CC206 Black',
    inspiration: 'Lokomotif hitam dengan karakter tegas',
    distanceRequirementKm: 700,
    coinPrice: 20,
    assetPath: 'assets/images/games/train_runner/v3/skins/cc206_black.webp',
  ),
  RailAdventureSkin(
    id: 'gajah_power',
    name: 'CC300',
    inspiration: 'Lokomotif modern untuk perjalanan jauh',
    distanceRequirementKm: 900,
    coinPrice: 35,
    assetPath: 'assets/images/games/train_runner/v3/skins/cc300.webp',
  ),
  RailAdventureSkin(
    id: 'karya_nusantara',
    name: 'KRL Commuter',
    inspiration: 'Kereta perkotaan yang lincah dan ceria',
    distanceRequirementKm: 1200,
    coinPrice: 50,
    assetPath: 'assets/images/games/train_runner/v3/skins/krl.webp',
  ),
  RailAdventureSkin(
    id: 'lrt_jabodebek',
    name: 'LRT Jabodebek',
    inspiration: 'Kereta ringan futuristis dari Jabodebek',
    distanceRequirementKm: 1600,
    coinPrice: 70,
    assetPath: 'assets/images/games/train_runner/v3/skins/lrt_jabodebek.webp',
  ),
];

RailAdventureSkin railAdventureSkinById(String id) =>
    railAdventureSkins.firstWhere(
      (skin) => skin.id == id,
      orElse: () => railAdventureSkins.first,
    );

class RailAdventureMission {
  const RailAdventureMission({
    required this.id,
    required this.title,
    required this.city,
    required this.targetScore,
    required this.targetCoins,
    required this.targetDucks,
    required this.targetObstaclesBroken,
    required this.rewardCoins,
  });

  final String id;
  final String title;
  final String city;
  final int targetScore;
  final int targetCoins;
  final int targetDucks;
  final int targetObstaclesBroken;
  final int rewardCoins;

  bool isCompleted({
    required int score,
    required int coins,
    required int successfulDucks,
    required int obstaclesBroken,
  }) =>
      score >= targetScore &&
      coins >= targetCoins &&
      successfulDucks >= targetDucks &&
      obstaclesBroken >= targetObstaclesBroken;

  String get objectiveLabel {
    if (targetDucks > 0) {
      return 'Capai $targetScore · merunduk aman $targetDucks×';
    }
    if (targetObstaclesBroken > 0) {
      return 'Capai $targetScore · hancurkan $targetObstaclesBroken rintangan';
    }
    return 'Capai $targetScore · kumpulkan $targetCoins coin';
  }
}

const railAdventureMissions = <RailAdventureMission>[
  RailAdventureMission(
    id: 'jakarta_explorer',
    title: 'Jakarta Explorer',
    city: 'Jakarta',
    targetScore: 4000,
    targetCoins: 8,
    targetDucks: 0,
    targetObstaclesBroken: 0,
    rewardCoins: 5,
  ),
  RailAdventureMission(
    id: 'cirebon_navigator',
    title: 'Cirebon Navigator',
    city: 'Cirebon',
    targetScore: 8000,
    targetCoins: 0,
    targetDucks: 2,
    targetObstaclesBroken: 0,
    rewardCoins: 10,
  ),
  RailAdventureMission(
    id: 'yogyakarta_express',
    title: 'Yogyakarta Express',
    city: 'Yogyakarta',
    targetScore: 10000,
    targetCoins: 0,
    targetDucks: 0,
    targetObstaclesBroken: 3,
    rewardCoins: 15,
  ),
];

RailAdventureMission? nextRailAdventureMission(Set<String> completedIds) {
  for (final mission in railAdventureMissions) {
    if (!completedIds.contains(mission.id)) return mission;
  }
  return null;
}

enum RailAdventureTheme { jakarta, cirebon, yogyakarta }

extension RailAdventureThemeData on RailAdventureTheme {
  String get city => switch (this) {
    RailAdventureTheme.jakarta => 'Jakarta',
    RailAdventureTheme.cirebon => 'Cirebon',
    RailAdventureTheme.yogyakarta => 'Yogyakarta',
  };

  int get threshold => switch (this) {
    RailAdventureTheme.jakarta => 0,
    RailAdventureTheme.cirebon => 4000,
    RailAdventureTheme.yogyakarta => 8000,
  };

  String get farAsset => 'games/train_runner/v3/themes/${name}_far.webp';

  String get midAsset => 'games/train_runner/v3/themes/${name}_mid.webp';
}

RailAdventureTheme railAdventureThemeForScore(int score) {
  if (score >= 8000) return RailAdventureTheme.yogyakarta;
  if (score >= 4000) return RailAdventureTheme.cirebon;
  return RailAdventureTheme.jakarta;
}

enum RailAdventurePurchaseResult {
  purchased,
  alreadyOwned,
  notEnoughKilometers,
  notEnoughCoins,
  unknownSkin,
}
