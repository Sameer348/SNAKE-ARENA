import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/game_settings.dart';
import '../../models/game_stats.dart';

/// On-device persistence (iOS UserDefaults via shared_preferences).
/// Nothing here is ever sent off the device.
class StorageService {
  StorageService(this._prefs);

  static const settingsKey = 'snake_arena.settings.v1';
  static const statsKey = 'snake_arena.stats.v1';
  static const dailyKey = 'snake_arena.daily.v1';

  final SharedPreferences _prefs;

  static Future<StorageService> open() async =>
      StorageService(await SharedPreferences.getInstance());

  Map<String, Object?>? _readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final v = jsonDecode(raw);
      return v is Map<String, Object?> ? v : null;
    } on FormatException {
      return null;
    }
  }

  GameSettings loadSettings() {
    final j = _readJson(settingsKey);
    return j == null ? GameSettings() : GameSettings.fromJson(j);
  }

  GameStats loadStats() {
    final j = _readJson(statsKey);
    return j == null ? GameStats() : GameStats.fromJson(j);
  }

  Map<String, Object?>? loadDaily() => _readJson(dailyKey);

  Future<void> saveSettings(GameSettings s) => _prefs.setString(settingsKey, jsonEncode(s.toJson()));

  Future<void> saveStats(GameStats s) => _prefs.setString(statsKey, jsonEncode(s.toJson()));

  Future<void> saveDaily(Map<String, Object?> d) => _prefs.setString(dailyKey, jsonEncode(d));

  /// Clears progress and challenges. Settings are kept unless [settings].
  Future<void> reset({bool settings = false}) async {
    await _prefs.remove(statsKey);
    await _prefs.remove(dailyKey);
    if (settings) await _prefs.remove(settingsKey);
  }
}
