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
    name: 'Pelopor',
    inspiration: 'Terinspirasi lokomotif heritage',
    distanceRequirementKm: 0,
    coinPrice: 0,
    assetPath: 'assets/images/games/train_runner/v3/skins/pelopor.png',
  ),
  RailAdventureSkin(
    id: 'lintas_jawa',
    name: 'Lintas Jawa',
    inspiration: 'Terinspirasi lokomotif klasik',
    distanceRequirementKm: 400,
    coinPrice: 10,
    assetPath: 'assets/images/games/train_runner/v3/skins/lintas_jawa.png',
  ),
  RailAdventureSkin(
    id: 'argo_swift',
    name: 'Argo Swift',
    inspiration: 'Terinspirasi lokomotif ramping',
    distanceRequirementKm: 700,
    coinPrice: 20,
    assetPath: 'assets/images/games/train_runner/v3/skins/argo_swift.png',
  ),
  RailAdventureSkin(
    id: 'gajah_power',
    name: 'Gajah Power',
    inspiration: 'Terinspirasi lokomotif modern',
    distanceRequirementKm: 900,
    coinPrice: 35,
    assetPath: 'assets/images/games/train_runner/v3/skins/gajah_power.png',
  ),
  RailAdventureSkin(
    id: 'karya_nusantara',
    name: 'Karya Nusantara',
    inspiration: 'Terinspirasi kabin generasi baru',
    distanceRequirementKm: 1200,
    coinPrice: 50,
    assetPath: 'assets/images/games/train_runner/v3/skins/karya_nusantara.png',
  ),
];

RailAdventureSkin railAdventureSkinById(String id) =>
    railAdventureSkins.firstWhere(
      (skin) => skin.id == id,
      orElse: () => railAdventureSkins.first,
    );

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

  String get farAsset => 'games/train_runner/v3/themes/${name}_far.png';

  String get midAsset => 'games/train_runner/v3/themes/${name}_mid.png';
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
