import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/rail_rush_progress.dart';

class RailRushProgressStore {
  RailRushProgressStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences;

  static const key = 'railRush.v2';
  static const legacyKey = 'railRush.v1';
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _instance =>
      _preferences ??= SharedPreferencesAsync();

  Future<RailRushProgress> load() async {
    try {
      final encoded =
          await _instance.getString(key) ??
          await _instance.getString(legacyKey);
      if (encoded == null) return const RailRushProgress();
      return RailRushProgress.fromJson(jsonDecode(encoded));
    } catch (_) {
      return const RailRushProgress();
    }
  }

  Future<void> save(RailRushProgress progress) async {
    try {
      await _instance.setString(key, jsonEncode(progress.toJson()));
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await _instance.remove(key);
      await _instance.remove(legacyKey);
    } catch (_) {}
  }
}
