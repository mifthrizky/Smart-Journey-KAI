import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_nusantara/features/train_runner/domain/rail_adventure_catalog.dart';

void main() {
  test('scene thresholds select the highest reached city', () {
    expect(railAdventureThemeForScore(0), RailAdventureTheme.jakarta);
    expect(railAdventureThemeForScore(3999), RailAdventureTheme.jakarta);
    expect(railAdventureThemeForScore(4000), RailAdventureTheme.cirebon);
    expect(railAdventureThemeForScore(7999), RailAdventureTheme.cirebon);
    expect(railAdventureThemeForScore(8000), RailAdventureTheme.yogyakarta);
    expect(railAdventureThemeForScore(9000), RailAdventureTheme.yogyakarta);
  });

  test('six demo skins have unique ids and usable assets', () {
    expect(railAdventureSkins, hasLength(6));
    expect(railAdventureSkins.map((skin) => skin.id).toSet(), hasLength(6));
    expect(
      railAdventureSkins.every(
        (skin) => skin.assetPath.endsWith('.webp') && skin.name.isNotEmpty,
      ),
      isTrue,
    );
    expect(railAdventureSkins.first.coinPrice, 0);
    expect(railAdventureSkins.first.name, 'Rail Clinic');
    expect(railAdventureSkins.last.id, 'lrt_jabodebek');
    expect(
      railAdventureSkins
          .skip(1)
          .every(
            (skin) => skin.coinPrice > 0 && skin.distanceRequirementKm > 0,
          ),
      isTrue,
    );
  });

  test('city missions have ordered targets and distinct coin rewards', () {
    expect(railAdventureMissions, hasLength(3));
    expect(
      railAdventureMissions.map((mission) => mission.targetScore),
      orderedEquals([4000, 8000, 10000]),
    );
    expect(
      railAdventureMissions.map((mission) => mission.rewardCoins),
      orderedEquals([5, 10, 15]),
    );
    expect(nextRailAdventureMission(const <String>{})?.id, 'jakarta_explorer');
    expect(
      nextRailAdventureMission(const {'jakarta_explorer'})?.id,
      'cirebon_navigator',
    );
    expect(
      nextRailAdventureMission(
        railAdventureMissions.map((mission) => mission.id).toSet(),
      ),
      isNull,
    );
  });
}
