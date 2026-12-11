import 'dart:math' as math;

import '../../models/daily_challenge.dart';
import '../../models/game_result.dart';

/// Offline daily challenges derived from the device's local date.
///
/// The three challenges for a day are generated deterministically from
/// the date, so they are the same all day without any server. Progress and
/// completion are stored per day key, and a completed challenge can never
/// be rewarded twice for the same day.
class DailyChallengeState {
  DailyChallengeState({
    required this.dayKey,
    required this.challenges,
    Map<String, int>? progress,
    Set<String>? completed,
  }) : progress = progress ?? {},
       completed = completed ?? {};

  final String dayKey;
  final List<DailyChallenge> challenges;
  final Map<String, int> progress;
  final Set<String> completed;

  static String keyFor(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static List<DailyChallenge> generate(DateTime day) {
    final seed = day.year * 10000 + day.month * 100 + day.day;
    final rng = math.Random(seed);
    const templates = <ChallengeKind, List<int>>{
      ChallengeKind.food: [60, 100, 150, 200],
      ChallengeKind.survive: [90, 120, 180, 240],
      ChallengeKind.length: [60, 90, 120, 160],
      ChallengeKind.kills: [1, 2, 3, 5],
      ChallengeKind.score: [400, 700, 1000, 1500],
      ChallengeKind.games: [2, 3, 4, 5],
    };
    final kinds = templates.keys.toList()..shuffle(rng);
    return [
      for (final k in kinds.take(3))
        () {
          final opts = templates[k]!;
          final target = opts[rng.nextInt(opts.length)];
          return DailyChallenge(id: '${k.name}_$target', kind: k, target: target);
        }(),
    ];
  }

  factory DailyChallengeState.forDay(DateTime day, [Map<String, Object?>? saved]) {
    final key = keyFor(day);
    final list = generate(day);
    if (saved != null && saved['day'] == key) {
      final prog = <String, int>{};
      final rawP = saved['progress'];
      if (rawP is Map) {
        rawP.forEach((k, v) {
          if (k is String && v is num) prog[k] = v.toInt();
        });
      }
      final done = <String>{};
      final rawC = saved['completed'];
      if (rawC is List) done.addAll(rawC.whereType<String>());
      return DailyChallengeState(dayKey: key, challenges: list, progress: prog, completed: done);
    }
    return DailyChallengeState(dayKey: key, challenges: list);
  }

  Map<String, Object?> toJson() => {
    'day': dayKey,
    'progress': progress,
    'completed': completed.toList(),
  };

  int progressOf(DailyChallenge c) => math.min(progress[c.id] ?? 0, c.target);
  bool isDone(DailyChallenge c) => completed.contains(c.id);

  /// Applies a finished game. Returns challenges newly completed by it.
  List<DailyChallenge> apply(GameResult r) {
    final newly = <DailyChallenge>[];
    for (final c in challenges) {
      if (completed.contains(c.id)) continue;
      final value = switch (c.kind) {
        ChallengeKind.food => r.foodEaten,
        ChallengeKind.kills => r.kills,
        ChallengeKind.games => 1,
        ChallengeKind.survive => r.survivalSeconds.floor(),
        ChallengeKind.length => r.maxLength,
        ChallengeKind.score => r.score,
      };
      final before = progress[c.id] ?? 0;
      progress[c.id] = c.cumulative ? before + value : math.max(before, value);
      if (progress[c.id]! >= c.target) {
        completed.add(c.id);
        newly.add(c);
      }
    }
    return newly;
  }
}
