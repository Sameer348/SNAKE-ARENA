import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/pressable.dart';
import '../../widgets/indicators/stat_tile.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';
import '../gameplay/gameplay_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final prog = app.progression;
    return ScreenScaffold(
      title: 'Game Modes',
      child: ListenableBuilder(
        listenable: prog,
        builder: (context, _) {
          final s = prog.settings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 30),
            children: [
              const SectionLabel('Difficulty'),
              NeonSegmented<Difficulty>(
                values: Difficulty.values,
                selected: Difficulty.values[s.difficulty],
                label: (d) => d.title,
                onChanged: (d) {
                  s.difficulty = d.index;
                  prog.saveSettings();
                },
              ),
              const SizedBox(height: 6),
              for (final mode in GameMode.values) ...[
                const SizedBox(height: 12),
                _ModeCard(
                  mode: mode,
                  best: prog.stats.bestByMode[mode.name] ?? 0,
                  difficulty: mode == GameMode.practice ? 'Relaxed' : Difficulty.values[s.difficulty].title,
                  extra: mode == GameMode.timeChallenge
                      ? NeonSegmented<int>(
                          values: const [60, 120, 180, 300],
                          selected: s.timeChallengeSeconds,
                          label: (v) => '${v ~/ 60} MIN',
                          color: mode.accent,
                          onChanged: (v) {
                            s.timeChallengeSeconds = v;
                            prog.saveSettings();
                          },
                        )
                      : null,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.mode, required this.best, required this.difficulty, this.extra});

  final GameMode mode;
  final int best;
  final String difficulty;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = mode.accent;
    return GlassPanel(
      accent: c,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Pressable(
            onTap: () => startGame(context, mode),
            semanticLabel: 'Play ${mode.title}',
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: c.withValues(alpha: 0.15),
                    border: Border.all(color: c.withValues(alpha: 0.6)),
                  ),
                  child: Icon(mode.icon, color: c, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mode.title.toUpperCase(), style: AppText.heading.copyWith(color: c)),
                      const SizedBox(height: 3),
                      Text(mode.tagline, style: AppText.body.copyWith(fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('BEST ${formatNumber(best)} · $difficulty', style: AppText.label.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c),
                  child: const Icon(Icons.play_arrow_rounded, color: AppColors.bgDeep, size: 30),
                ),
              ],
            ),
          ),
          if (extra != null) ...[const SizedBox(height: 12), extra!],
        ],
      ),
    );
  }
}
