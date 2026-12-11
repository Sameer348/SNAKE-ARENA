import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/panels/glass_panel.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.mode, required this.onResume, required this.onRestart, required this.onEnd});

  final GameMode mode;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: ColoredBox(
        color: const Color(0x99050814),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: GlassPanel(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                  accent: mode.accent,
                  highlighted: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('PAUSED', style: AppText.title.copyWith(color: mode.accent)),
                      const SizedBox(height: 4),
                      Text(mode.title, style: AppText.body),
                      const SizedBox(height: 22),
                      SizedBox(width: double.infinity, child: NeonButton(label: 'RESUME', icon: Icons.play_arrow_rounded, onTap: onResume)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: NeonButton(label: 'RESTART', icon: Icons.replay_rounded, filled: false, color: AppColors.cyan, onTap: onRestart),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: NeonButton(
                          label: mode == GameMode.practice ? 'END SESSION' : 'END GAME',
                          icon: Icons.flag_rounded,
                          filled: false,
                          color: AppColors.danger,
                          onTap: onEnd,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ListenableBuilder(
                        listenable: app.progression,
                        builder: (context, _) {
                          final s = app.progression.settings;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RoundIconButton(
                                icon: s.music ? Icons.music_note_rounded : Icons.music_off_rounded,
                                color: s.music ? AppColors.neonGreen : AppColors.textMuted,
                                semanticLabel: 'Music ${s.music ? 'on' : 'off'}',
                                onTap: () {
                                  s.music = !s.music;
                                  app.applySettings();
                                  app.progression.saveSettings();
                                },
                              ),
                              const SizedBox(width: 16),
                              RoundIconButton(
                                icon: s.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                                color: s.sound ? AppColors.neonGreen : AppColors.textMuted,
                                semanticLabel: 'Sound effects ${s.sound ? 'on' : 'off'}',
                                onTap: () {
                                  s.sound = !s.sound;
                                  app.applySettings();
                                  app.progression.saveSettings();
                                },
                              ),
                              const SizedBox(width: 16),
                              RoundIconButton(
                                icon: s.vibration ? Icons.vibration_rounded : Icons.phone_android_rounded,
                                color: s.vibration ? AppColors.neonGreen : AppColors.textMuted,
                                semanticLabel: 'Vibration ${s.vibration ? 'on' : 'off'}',
                                onTap: () {
                                  s.vibration = !s.vibration;
                                  app.applySettings();
                                  app.progression.saveSettings();
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
