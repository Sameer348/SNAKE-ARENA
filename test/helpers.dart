import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snake_arena/data/arenas.dart';
import 'package:snake_arena/data/skins.dart';
import 'package:snake_arena/game/engine/game_world.dart';
import 'package:snake_arena/game/systems/mode_rules.dart';
import 'package:snake_arena/models/game_mode.dart';
import 'package:snake_arena/models/game_result.dart';
import 'package:snake_arena/services/app_services.dart';
import 'package:snake_arena/services/audio/audio_service.dart';
import 'package:snake_arena/services/audio/haptics_service.dart';
import 'package:snake_arena/services/progression/progression_service.dart';
import 'package:snake_arena/services/storage/storage_service.dart';

GameWorld makeWorld(
  int? ai, {
  GameMode mode = GameMode.classic,
  Difficulty d = Difficulty.normal,
  int seed = 1,
  int? foodTarget,
}) => GameWorld(
  rules: ModeRules.of(mode, d, aiOverride: ai, timeChallengeSeconds: 60),
  playerSkin: kSkins.first,
  aiSkins: kSkins.skip(1).toList(),
  foodPalette: [for (final c in kArenas.first.foodColors) c.toARGB32()],
  seed: seed,
  foodTarget: foodTarget,
);

/// Runs the world for [seconds] at 60 Hz.
void run(GameWorld w, double seconds, {bool shieldPlayer = false}) {
  final frames = (seconds * 60).round();
  for (var i = 0; i < frames; i++) {
    if (shieldPlayer) w.player.shield = 1;
    w.update(1 / 60);
  }
}

Future<AppServices> makeServices([Map<String, Object> prefs = const {}, DateTime Function()? clock]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final storage = StorageService(await SharedPreferences.getInstance());
  return AppServices(
    storage: storage,
    progression: ProgressionService(storage, clock: clock),
    audio: AudioService(),
    haptics: HapticsService(),
  );
}

/// New services instance over the same stored preferences (an app restart).
Future<AppServices> makeServicesFrom(AppServices old) async {
  final storage = StorageService(await SharedPreferences.getInstance());
  return AppServices(
    storage: storage,
    progression: ProgressionService(storage),
    audio: AudioService(),
    haptics: HapticsService(),
  );
}

Widget wrap(AppServices s, Widget child) => AppScope(
  services: s,
  child: MaterialApp(home: child),
);

GameResult result({
  GameMode mode = GameMode.classic,
  Difficulty difficulty = Difficulty.normal,
  int score = 0,
  int maxLength = 20,
  double survival = 30,
  int rank = 5,
  int food = 10,
  int kills = 0,
  double boost = 0,
  int wave = 0,
  bool died = true,
}) => GameResult(
  mode: mode,
  difficulty: difficulty,
  score: score,
  length: maxLength,
  maxLength: maxLength,
  survivalSeconds: survival,
  bestRank: rank,
  foodEaten: food,
  kills: kills,
  boostSeconds: boost,
  wave: wave,
  died: died,
  aiCount: 10,
  crashes: died ? 1 : 0,
);
