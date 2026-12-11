import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/achievements.dart';
import '../../services/app_services.dart';
import '../../services/progression/progression_service.dart';
import '../../widgets/indicators/stat_tile.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';

/// Daily challenges, achievements and lifetime stats.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key, this.initialTab = 1});
  final int initialTab;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final prog = AppScope.of(context).progression;
    return ScreenScaffold(
      title: 'Progress',
      child: ListenableBuilder(
        listenable: prog,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: NeonSegmented<int>(
                values: const [0, 1, 2],
                selected: _tab,
                label: (i) => const ['DAILY', 'TROPHIES', 'STATS'][i],
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => _daily(prog),
                1 => _trophies(prog),
                _ => _stats(prog),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _daily(ProgressionService prog) {
    final daily = prog.daily;
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(
          'New challenges in ${left.inHours}h ${left.inMinutes % 60}m · based on this device\'s date',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 12),
        for (final c in daily.challenges) ...[
          GlassPanel(
            accent: daily.isDone(c) ? AppColors.neonGreen : AppColors.magenta,
            highlighted: daily.isDone(c),
            child: Row(
              children: [
                Icon(daily.isDone(c) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: daily.isDone(c) ? AppColors.neonGreen : AppColors.magenta, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: AppText.heading.copyWith(fontSize: 15)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: daily.progressOf(c) / c.target,
                          minHeight: 8,
                          backgroundColor: AppColors.panelEdge,
                          color: daily.isDone(c) ? AppColors.neonGreen : AppColors.magenta,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${daily.progressOf(c)} / ${c.target}${c.cumulative ? ' today' : ' (best single game)'}', style: AppText.label.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'Completed challenges: ${prog.stats.dailyChallengesCompleted}. They unlock the Cosmic and Aurora skins.',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _trophies(ProgressionService prog) {
    final got = prog.stats.achievements;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text('${got.length} / ${kAchievements.length} EARNED', textAlign: TextAlign.center, style: AppText.label.copyWith(color: AppColors.gold)),
        const SizedBox(height: 10),
        for (final a in kAchievements) ...[
          GlassPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            accent: got.contains(a.id) ? AppColors.gold : null,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: got.contains(a.id) ? AppColors.gold.withValues(alpha: 0.18) : const Color(0x22000000),
                    border: Border.all(color: got.contains(a.id) ? AppColors.gold : AppColors.panelEdge),
                  ),
                  child: Icon(got.contains(a.id) ? a.icon : Icons.lock_rounded,
                      color: got.contains(a.id) ? AppColors.gold : AppColors.textMuted, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title, style: AppText.heading.copyWith(fontSize: 15, color: got.contains(a.id) ? AppColors.textPrimary : AppColors.textSecondary)),
                      Text(a.description, style: AppText.body.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _stats(ProgressionService prog) {
    final s = prog.stats;
    final rows = <(String, String, IconData)>[
      ('Best score', formatNumber(s.bestScore), Icons.emoji_events_rounded),
      ('Games played', formatNumber(s.gamesPlayed), Icons.sports_esports_rounded),
      ('Orbs collected', formatNumber(s.totalFood), Icons.bubble_chart_rounded),
      ('Rivals eliminated', formatNumber(s.totalKills), Icons.bolt_rounded),
      ('Longest snake', '${s.longestSnake} segments', Icons.straighten_rounded),
      ('Longest survival', formatDuration(s.bestSurvivalSeconds.toDouble()), Icons.timer_rounded),
      ('Total play time', formatDuration(s.totalSurvivalSeconds.toDouble()), Icons.hourglass_bottom_rounded),
      ('Highest rank', s.highestRank == 0 ? '—' : '#${s.highestRank}', Icons.leaderboard_rounded),
      ('Daily challenges', '${s.dailyChallengesCompleted}', Icons.today_rounded),
      ('Skins unlocked', '${prog.unlockedSkins.length}', Icons.palette_rounded),
      ('Arenas unlocked', '${prog.unlockedArenaCount}', Icons.public_rounded),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        GlassPanel(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
          child: Column(
            children: [
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Icon(r.$3, size: 18, color: AppColors.cyan),
                      const SizedBox(width: 12),
                      Expanded(child: Text(r.$1, style: AppText.body.copyWith(color: AppColors.textPrimary))),
                      Text(r.$2, style: AppText.number.copyWith(fontSize: 16)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text('All statistics are stored only on this device.', textAlign: TextAlign.center, style: AppText.body.copyWith(fontSize: 12)),
      ],
    );
  }
}
