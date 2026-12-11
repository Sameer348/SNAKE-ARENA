enum ChallengeKind { food, survive, length, kills, score, games }

class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.kind,
    required this.target,
  });

  /// Unique within its day, e.g. "food_100".
  final String id;
  final ChallengeKind kind;
  final int target;

  /// Whether progress accumulates across games that day (true) or must be
  /// reached within a single game (false).
  bool get cumulative =>
      kind == ChallengeKind.food || kind == ChallengeKind.kills || kind == ChallengeKind.games;

  String get title => switch (kind) {
    ChallengeKind.food => 'Collect $target orbs today',
    ChallengeKind.survive => 'Survive ${_time(target)} in one game',
    ChallengeKind.length => 'Grow to $target segments',
    ChallengeKind.kills => 'Eliminate $target rival snakes today',
    ChallengeKind.score => 'Score $target in one game',
    ChallengeKind.games => 'Play $target games today',
  };

  static String _time(int s) => s >= 60 && s % 60 == 0 ? '${s ~/ 60} min' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
