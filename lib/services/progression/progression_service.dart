import 'package:flutter/foundation.dart';

import '../../data/achievements.dart';
import '../../data/arenas.dart';
import '../../data/skins.dart';
import '../../models/achievement.dart';
import '../../models/arena_theme.dart';
import '../../models/daily_challenge.dart';
import '../../models/game_mode.dart';
import '../../models/game_result.dart';
import '../../models/game_settings.dart';
import '../../models/game_stats.dart';
import '../../models/snake_skin.dart';
import '../storage/storage_service.dart';
import 'daily_challenges.dart';

/// What a finished game changed, for the game-over screen.
class GameOverSummary {
  const GameOverSummary({
    required this.result,
    required this.newBest,
    required this.previousBest,
    required this.newAchievements,
    required this.newSkins,
    required this.newArenas,
    required this.completedChallenges,
  });

  final GameResult result;
  final bool newBest;
  final int previousBest;
  final List<Achievement> newAchievements;
  final List<SnakeSkin> newSkins;
  final List<ArenaTheme> newArenas;
  final List<DailyChallenge> completedChallenges;
}

/// Local progression: stats, unlocks, achievements, daily challenges and
/// settings. All state lives on the device through [StorageService].
class ProgressionService extends ChangeNotifier {
  ProgressionService(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    settings = _storage.loadSettings();
    stats = _storage.loadStats();
    _daily = DailyChallengeState.forDay(_clock(), _storage.loadDaily());
    _sanitizeSelection();
  }

  final StorageService _storage;
  final DateTime Function() _clock;
  late GameSettings settings;
  late GameStats stats;
  late DailyChallengeState _daily;

  /// Today's challenges (regenerated when the local date changes).
  DailyChallengeState get daily {
    final key = DailyChallengeState.keyFor(_clock());
    if (key != _daily.dayKey) {
      _daily = DailyChallengeState.forDay(_clock());
    }
    return _daily;
  }

  SnakeSkin get selectedSkin => skinById(settings.selectedSkin);
  ArenaTheme get selectedArena => arenaById(settings.selectedArena);

  bool isSkinUnlocked(SnakeSkin s) => s.unlock.isMet(stats);
  bool isArenaUnlocked(ArenaTheme a) => a.unlock.isMet(stats);

  List<SnakeSkin> get unlockedSkins => kSkins.where(isSkinUnlocked).toList();
  int get unlockedArenaCount => kArenas.where(isArenaUnlocked).length;

  String achievementTitle(String? id) =>
      kAchievements.firstWhere((a) => a.id == id, orElse: () => kAchievements.first).title;

  void _sanitizeSelection() {
    if (!isSkinUnlocked(selectedSkin)) settings.selectedSkin = kSkins.first.id;
    if (!isArenaUnlocked(selectedArena)) settings.selectedArena = kArenas.first.id;
  }

  Future<void> selectSkin(SnakeSkin s) async {
    if (!isSkinUnlocked(s)) return;
    settings.selectedSkin = s.id;
    await saveSettings();
  }

  Future<void> selectArena(ArenaTheme a) async {
    if (!isArenaUnlocked(a)) return;
    settings.selectedArena = a.id;
    await saveSettings();
  }

  Future<void> saveSettings() async {
    notifyListeners();
    await _storage.saveSettings(settings);
  }

  /// Records a finished game and returns what it unlocked.
  Future<GameOverSummary> recordGame(GameResult r) async {
    final skinsBefore = kSkins.where(isSkinUnlocked).map((s) => s.id).toSet();
    final arenasBefore = kArenas.where(isArenaUnlocked).map((a) => a.id).toSet();
    final previousBest = stats.bestScore;

    stats.gamesPlayed++;
    stats.totalFood += r.foodEaten;
    stats.totalKills += r.kills;
    stats.totalSurvivalSeconds += r.survivalSeconds.floor();
    if (r.survivalSeconds.floor() > stats.bestSurvivalSeconds) {
      stats.bestSurvivalSeconds = r.survivalSeconds.floor();
    }
    if (r.maxLength > stats.longestSnake) stats.longestSnake = r.maxLength;
    if (r.bestRank > 0 && (stats.highestRank == 0 || r.bestRank < stats.highestRank)) {
      stats.highestRank = r.bestRank;
    }
    var newBest = false;
    if (r.mode.countsForBest && r.score > stats.bestScore) {
      stats.bestScore = r.score;
      newBest = previousBest > 0 || r.score > 0;
    }
    final modeKey = r.mode.name;
    if (r.score > (stats.bestByMode[modeKey] ?? 0)) stats.bestByMode[modeKey] = r.score;

    final completed = daily.apply(r);
    stats.dailyChallengesCompleted += completed.length;

    final newAch = evaluateAchievements(r);

    await _storage.saveStats(stats);
    await _storage.saveDaily(_daily.toJson());
    notifyListeners();

    return GameOverSummary(
      result: r,
      newBest: newBest,
      previousBest: previousBest,
      newAchievements: newAch,
      newSkins: kSkins.where((s) => isSkinUnlocked(s) && !skinsBefore.contains(s.id)).toList(),
      newArenas: kArenas.where((a) => isArenaUnlocked(a) && !arenasBefore.contains(a.id)).toList(),
      completedChallenges: completed,
    );
  }

  /// Unlocks every achievement whose condition now holds. Repeats until
  /// stable, since achievement counts can unlock further achievements.
  List<Achievement> evaluateAchievements(GameResult? r) {
    final unlocked = <Achievement>[];
    for (final a in kAchievements) {
      if (stats.achievements.contains(a.id)) continue;
      if (a.check(stats, r)) {
        stats.achievements.add(a.id);
        unlocked.add(a);
      }
    }
    return unlocked;
  }

  Future<void> resetProgress() async {
    await _storage.reset();
    stats = GameStats();
    _daily = DailyChallengeState.forDay(_clock());
    settings.selectedSkin = kSkins.first.id;
    settings.selectedArena = kArenas.first.id;
    await _storage.saveSettings(settings);
    notifyListeners();
  }
}
