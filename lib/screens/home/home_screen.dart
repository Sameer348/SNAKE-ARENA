import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/arenas.dart';
import '../../data/skins.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/buttons/pressable.dart';
import '../../widgets/game_logo.dart';
import '../../widgets/indicators/stat_tile.dart';
import '../../widgets/menu_background.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/snake_preview.dart';
import '../achievements/achievements_screen.dart';
import '../arena/arena_screen.dart';
import '../game_modes/mode_select_screen.dart';
import '../gameplay/gameplay_screen.dart';
import '../settings/settings_screen.dart';
import '../skins/skins_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final prog = app.progression;
    return Scaffold(
      body: ListenableBuilder(
        listenable: prog,
        builder: (context, _) {
          final s = prog.settings;
          final stats = prog.stats;
          final skin = prog.selectedSkin;
          final daily = prog.daily;
          final dailyDone = daily.challenges.where(daily.isDone).length;
          final reduced = s.reducedMotion;
          void go(Widget page) => Navigator.of(context).push(fadeRoute(page, reducedMotion: reduced));

          return MenuBackground(
            animate: !reduced,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, c) {
                  final compact = c.maxHeight < 700;
                  final maxW = c.maxWidth > 520 ? 520.0 : c.maxWidth;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxW, minHeight: c.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _SoundToggle(on: s.sound || s.music),
                                const Spacer(),
                                RoundIconButton(
                                  icon: Icons.settings_rounded,
                                  semanticLabel: 'Settings',
                                  onTap: () => go(const SettingsScreen()),
                                ),
                              ],
                            ),
                            SizedBox(height: compact ? 4 : 16),
                            GameLogo(size: compact ? 46 : 58),
                            SizedBox(height: compact ? 10 : 22),
                            Pressable(
                              onTap: () => go(const SkinsScreen()),
                              semanticLabel: 'Selected snake ${skin.name}. Change skin',
                              child: GlassPanel(
                                padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                                accent: skin.glowColor,
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: compact ? 92 : 120,
                                      width: double.infinity,
                                      child: SnakePreview(skin: skin, animate: !reduced, segments: 20),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(skin.name.toUpperCase(), style: AppText.heading.copyWith(color: skin.glowColor)),
                                        const SizedBox(width: 8),
                                        Text('${prog.unlockedSkins.length}/${kSkins.length}', style: AppText.label),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            GlassPanel(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                              child: Row(
                                children: [
                                  Expanded(child: StatTile(label: 'Best', value: formatNumber(stats.bestScore), icon: Icons.emoji_events_rounded, color: AppColors.gold)),
                                  Expanded(child: StatTile(label: 'Games', value: formatNumber(stats.gamesPlayed), icon: Icons.sports_esports_rounded, color: AppColors.cyan)),
                                  Expanded(child: StatTile(label: 'Top rank', value: stats.highestRank == 0 ? '—' : '#${stats.highestRank}', icon: Icons.leaderboard_rounded, color: AppColors.neonGreen)),
                                ],
                              ),
                            ),
                            SizedBox(height: compact ? 14 : 22),
                            SizedBox(
                              width: double.infinity,
                              child: NeonButton(
                                label: 'PLAY',
                                icon: Icons.play_arrow_rounded,
                                height: compact ? 62 : 70,
                                fontSize: 24,
                                onTap: () => startGame(context, GameMode.classic),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('Classic · ${Difficulty.values[s.difficulty].title}', style: AppText.label),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: _MenuTile(icon: Icons.grid_view_rounded, label: 'Modes', color: AppColors.cyan, onTap: () => go(const ModeSelectScreen()))),
                                const SizedBox(width: 10),
                                Expanded(child: _MenuTile(icon: Icons.palette_rounded, label: 'Skins', color: AppColors.neonGreen, onTap: () => go(const SkinsScreen()))),
                                const SizedBox(width: 10),
                                Expanded(child: _MenuTile(icon: Icons.public_rounded, label: 'Arenas', badge: '${prog.unlockedArenaCount}/${kArenas.length}', color: AppColors.violet, onTap: () => go(const ArenaScreen()))),
                                const SizedBox(width: 10),
                                Expanded(child: _MenuTile(icon: Icons.emoji_events_rounded, label: 'Trophies', color: AppColors.gold, onTap: () => go(const AchievementsScreen()))),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Pressable(
                              onTap: () => go(const AchievementsScreen(initialTab: 0)),
                              semanticLabel: 'Daily challenges, $dailyDone of 3 done',
                              child: GlassPanel(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                accent: AppColors.magenta,
                                child: Row(
                                  children: [
                                    const Icon(Icons.today_rounded, color: AppColors.magenta),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('DAILY CHALLENGES', style: AppText.label.copyWith(color: AppColors.magenta)),
                                          const SizedBox(height: 2),
                                          Text(
                                            daily.challenges.firstWhere((c) => !daily.isDone(c), orElse: () => daily.challenges.first).title,
                                            style: AppText.body.copyWith(color: AppColors.textPrimary),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text('$dailyDone/3', style: AppText.number.copyWith(fontSize: 18, color: AppColors.magenta)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text('Offline · No ads · No tracking', style: AppText.label.copyWith(color: AppColors.textMuted, fontSize: 10)),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.label, required this.color, required this.onTap, this.badge});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: GlassPanel(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        radius: 18,
        accent: color,
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            FittedBox(child: Text(label.toUpperCase(), style: AppText.label.copyWith(color: AppColors.textPrimary, fontSize: 11))),
            if (badge != null) Text(badge!, style: AppText.label.copyWith(fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

/// Quick mute toggle (music + effects) showing the current sound state.
class _SoundToggle extends StatelessWidget {
  const _SoundToggle({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return RoundIconButton(
      icon: on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
      color: on ? AppColors.neonGreen : AppColors.textMuted,
      semanticLabel: on ? 'Sound on. Tap to mute' : 'Sound off. Tap to unmute',
      onTap: () async {
        final s = app.progression.settings;
        final next = !on;
        s.sound = next;
        s.music = next;
        app.applySettings();
        await app.progression.saveSettings();
      },
    );
  }
}
