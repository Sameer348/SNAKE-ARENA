import 'package:flutter_test/flutter_test.dart';
import 'package:snake_arena/data/arenas.dart';
import 'package:snake_arena/data/skins.dart';
import 'package:snake_arena/models/daily_challenge.dart';
import 'package:snake_arena/models/game_mode.dart';
import 'package:snake_arena/models/game_settings.dart';
import 'package:snake_arena/services/progression/daily_challenges.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recording a game updates stats, best score and achievements', () async {
    final s = await makeServices();
    final p = s.progression;
    final sum = await p.recordGame(result(score: 600, food: 40, kills: 1, maxLength: 80, survival: 200, rank: 1));
    expect(p.stats.gamesPlayed, 1);
    expect(p.stats.bestScore, 600);
    expect(p.stats.totalFood, 40);
    expect(p.stats.highestRank, 1);
    expect(sum.newBest, isTrue);
    final ids = sum.newAchievements.map((a) => a.id).toSet();
    expect(ids, containsAll(['first_game', 'score_100', 'score_500', 'first_kill', 'survivor_3', 'champion']));
    // Achievements unlock arenas.
    expect(sum.newArenas.map((a) => a.id), containsAll(['galaxy', 'cyber', 'forest', 'candy']));
    // Achievements are not awarded twice.
    final again = await p.recordGame(result(score: 10));
    expect(again.newAchievements.map((a) => a.id), isNot(contains('first_game')));
    expect(again.newBest, isFalse);
  });

  test('practice never sets the global best score', () async {
    final s = await makeServices();
    await s.progression.recordGame(result(mode: GameMode.practice, score: 9999));
    expect(s.progression.stats.bestScore, 0);
    expect(s.progression.stats.bestByMode['practice'], 9999);
  });

  test('skins unlock from milestones and only unlocked skins can be selected', () async {
    final s = await makeServices();
    final p = s.progression;
    final fire = skinById('fire_red');
    expect(p.isSkinUnlocked(fire), isFalse);
    await p.selectSkin(fire);
    expect(p.settings.selectedSkin, 'neon_green');
    await p.recordGame(result());
    final sum = await p.recordGame(result());
    expect(sum.newSkins.map((k) => k.id), contains('fire_red'));
    await p.selectSkin(fire);
    expect(p.settings.selectedSkin, 'fire_red');
  });

  test('progress, settings and selections survive a restart (local storage)', () async {
    final s = await makeServices();
    await s.progression.recordGame(result(score: 700, food: 30));
    s.progression.settings
      ..music = false
      ..joystickSensitivity = 0.9
      ..leftHanded = true
      ..graphics = GraphicsQuality.low;
    await s.progression.saveSettings();
    await s.progression.selectArena(arenaById('galaxy'));

    // Re-open from the same stored values.
    final prefs = s.storage.loadStats();
    expect(prefs.bestScore, 700);
    final reloaded = await makeServicesFrom(s);
    expect(reloaded.progression.stats.bestScore, 700);
    expect(reloaded.progression.settings.music, isFalse);
    expect(reloaded.progression.settings.joystickSensitivity, 0.9);
    expect(reloaded.progression.settings.leftHanded, isTrue);
    expect(reloaded.progression.settings.graphics, GraphicsQuality.low);
    expect(reloaded.progression.settings.selectedArena, 'galaxy');
  });

  test('reset clears progress but keeps settings', () async {
    final s = await makeServices();
    await s.progression.recordGame(result(score: 700));
    s.progression.settings.music = false;
    await s.progression.saveSettings();
    await s.progression.resetProgress();
    expect(s.progression.stats.bestScore, 0);
    expect(s.progression.stats.achievements, isEmpty);
    expect(s.progression.settings.music, isFalse);
  });

  group('Daily challenges', () {
    test('same three challenges all day, different on other days', () {
      final a = DailyChallengeState.generate(DateTime(2026, 12, 11, 8));
      final b = DailyChallengeState.generate(DateTime(2026, 12, 11, 23));
      final c = DailyChallengeState.generate(DateTime(2026, 12, 12));
      expect(a.map((x) => x.id), b.map((x) => x.id));
      expect(a.length, 3);
      expect(a.map((x) => x.kind).toSet().length, 3);
      expect(
        List.generate(10, (i) => DailyChallengeState.generate(DateTime(2027, 1, 1 + i)).map((x) => x.id).join()).toSet().length,
        greaterThan(5),
      );
      expect(c, isNotEmpty);
    });

    test('cumulative progress, completion and no duplicate rewards', () {
      final st = DailyChallengeState(
        dayKey: '2026-12-11',
        challenges: const [DailyChallenge(id: 'food_100', kind: ChallengeKind.food, target: 100)],
      );
      expect(st.apply(result(food: 60)), isEmpty);
      expect(st.apply(result(food: 50)).length, 1);
      expect(st.apply(result(food: 500)), isEmpty, reason: 'already rewarded today');
      expect(st.isDone(st.challenges.first), isTrue);
    });

    test('single-game challenges need it in one game', () {
      final st = DailyChallengeState(
        dayKey: 'd',
        challenges: const [DailyChallenge(id: 'score_1000', kind: ChallengeKind.score, target: 1000)],
      );
      st.apply(result(score: 600));
      st.apply(result(score: 600));
      expect(st.completed, isEmpty);
      st.apply(result(score: 1000));
      expect(st.completed, contains('score_1000'));
    });

    test('a new local day starts fresh challenges', () async {
      var now = DateTime(2026, 12, 11, 22);
      final s = await makeServices(const {}, () => now);
      await s.progression.recordGame(result(food: 500, score: 3000, maxLength: 400, survival: 500, kills: 9));
      expect(s.progression.daily.completed.length, 3);
      expect(s.progression.stats.dailyChallengesCompleted, 3);
      now = DateTime(2026, 12, 12, 9);
      expect(s.progression.daily.dayKey, '2026-12-12');
      expect(s.progression.daily.completed, isEmpty);
    });
  });
}
