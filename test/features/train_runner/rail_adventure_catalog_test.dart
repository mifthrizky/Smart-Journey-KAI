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

  test('five demo skins have unique ids and usable assets', () {
    expect(railAdventureSkins, hasLength(5));
    expect(railAdventureSkins.map((skin) => skin.id).toSet(), hasLength(5));
    expect(
      railAdventureSkins.every(
        (skin) => skin.assetPath.endsWith('.png') && skin.name.isNotEmpty,
      ),
      isTrue,
    );
    expect(railAdventureSkins.first.coinPrice, 0);
    expect(
      railAdventureSkins
          .skip(1)
          .every(
            (skin) => skin.coinPrice > 0 && skin.distanceRequirementKm > 0,
          ),
      isTrue,
    );
  });
}
