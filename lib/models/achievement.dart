import 'package:flutter/widgets.dart';

import 'game_result.dart';
import 'game_stats.dart';

typedef AchievementCheck = bool Function(GameStats stats, GameResult? last);

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.check,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;

  /// Evaluated after stats are updated for a finished game.
  final AchievementCheck check;
}
