import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/game_settings.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/buttons/pressable.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';
import 'info_screens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final prog = app.progression;
    return ScreenScaffold(
      title: 'Settings',
      child: ListenableBuilder(
        listenable: prog,
        builder: (context, _) {
          final s = prog.settings;
          void save() {
            app.applySettings();
            prog.saveSettings();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
            children: [
              const SectionLabel('Audio & feedback'),
              GlassPanel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    _Toggle(icon: Icons.music_note_rounded, label: 'Background music', value: s.music, onChanged: (v) {
                      s.music = v;
                      save();
                    }),
                    _Toggle(icon: Icons.volume_up_rounded, label: 'Sound effects', value: s.sound, onChanged: (v) {
                      s.sound = v;
                      save();
                    }),
                    _Toggle(icon: Icons.vibration_rounded, label: 'Vibration', value: s.vibration, onChanged: (v) {
                      s.vibration = v;
                      save();
                      if (v) app.haptics.medium();
                    }),
                  ],
                ),
              ),
              const SectionLabel('Controls'),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.gamepad_rounded, color: AppColors.cyan, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Joystick sensitivity', style: AppText.body.copyWith(color: AppColors.textPrimary))),
                        Text('${(s.joystickSensitivity * 100).round()}%', style: AppText.number.copyWith(fontSize: 15)),
                      ],
                    ),
                    Slider(
                      value: s.joystickSensitivity,
                      divisions: 10,
                      label: '${(s.joystickSensitivity * 100).round()}%',
                      onChanged: (v) {
                        s.joystickSensitivity = v;
                        prog.saveSettings();
                      },
                    ),
                    Text('Higher = smaller dead zone and quicker turns.', style: AppText.body.copyWith(fontSize: 12)),
                    const SizedBox(height: 14),
                    Text('HANDEDNESS', style: AppText.label.copyWith(fontSize: 10)),
                    const SizedBox(height: 6),
                    NeonSegmented<bool>(
                      values: const [false, true],
                      selected: s.leftHanded,
                      label: (v) => v ? 'LEFT-HANDED' : 'RIGHT-HANDED',
                      onChanged: (v) {
                        s.leftHanded = v;
                        prog.saveSettings();
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.leftHanded ? 'Boost on the left, joystick on the right.' : 'Joystick on the left, boost on the right.',
                      style: AppText.body.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SectionLabel('Graphics & performance'),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('QUALITY', style: AppText.label.copyWith(fontSize: 10)),
                    const SizedBox(height: 6),
                    NeonSegmented<GraphicsQuality>(
                      values: GraphicsQuality.values,
                      selected: s.graphics,
                      label: (g) => g.name.toUpperCase(),
                      onChanged: (g) {
                        s.graphics = g;
                        prog.saveSettings();
                      },
                    ),
                    const SizedBox(height: 6),
                    Text('Low turns off glow, decorations and particles for older devices.', style: AppText.body.copyWith(fontSize: 12)),
                    const SizedBox(height: 14),
                    Text('FRAME RATE', style: AppText.label.copyWith(fontSize: 10)),
                    const SizedBox(height: 6),
                    NeonSegmented<FpsPreference>(
                      values: FpsPreference.values,
                      selected: s.fps,
                      label: (f) => f == FpsPreference.max ? 'MAX (120 HZ)' : 'BATTERY (60)',
                      onChanged: (f) {
                        s.fps = f;
                        prog.saveSettings();
                      },
                    ),
                    const SizedBox(height: 4),
                    _Toggle(icon: Icons.motion_photos_off_rounded, label: 'Reduced motion', value: s.reducedMotion, onChanged: (v) {
                      s.reducedMotion = v;
                      prog.saveSettings();
                    }),
                    Text('Removes screen shake, confetti and menu animation, and halves particles.', style: AppText.body.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              const SectionLabel('About'),
              GlassPanel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    _Link(icon: Icons.privacy_tip_rounded, label: 'Privacy', onTap: () => Navigator.of(context).push(fadeRoute(const PrivacyScreen(), reducedMotion: s.reducedMotion))),
                    _Link(icon: Icons.info_rounded, label: 'Credits', onTap: () => Navigator.of(context).push(fadeRoute(const CreditsScreen(), reducedMotion: s.reducedMotion))),
                  ],
                ),
              ),
              const SectionLabel('Data'),
              NeonButton(
                label: 'RESET PROGRESS',
                icon: Icons.delete_forever_rounded,
                filled: false,
                color: AppColors.danger,
                onTap: () => _confirmReset(context),
              ),
              const SizedBox(height: 18),
              Text('Snake Arena 1.0.0 · Works fully offline', textAlign: TextAlign.center, style: AppText.label.copyWith(color: AppColors.textMuted, fontSize: 10)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final app = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xCC050814),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassPanel(
          accent: AppColors.danger,
          highlighted: true,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 44),
              const SizedBox(height: 10),
              Text('RESET ALL PROGRESS?', style: AppText.heading.copyWith(color: AppColors.danger)),
              const SizedBox(height: 10),
              Text(
                'Your best scores, statistics, achievements, unlocked skins and arenas, and daily challenge progress will be erased from this device. This cannot be undone. Settings are kept.',
                textAlign: TextAlign.center,
                style: AppText.body,
              ),
              const SizedBox(height: 18),
              NeonButton(label: 'RESET', color: AppColors.danger, height: 50, onTap: () => Navigator.of(ctx).pop(true)),
              const SizedBox(height: 10),
              NeonButton(label: 'CANCEL', filled: false, color: AppColors.textSecondary, height: 50, onTap: () => Navigator.of(ctx).pop(false)),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      await app.progression.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress reset'), backgroundColor: AppColors.bgPanel),
        );
      }
    }
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.icon, required this.label, required this.value, required this.onChanged});

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onChanged(!value),
      semanticLabel: '$label ${value ? 'on' : 'off'}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: AppColors.cyan, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: AppText.body.copyWith(color: AppColors.textPrimary))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: value ? AppColors.neonGreen.withValues(alpha: 0.3) : AppColors.panelEdge,
                border: Border.all(color: value ? AppColors.neonGreen : AppColors.panelEdge),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(shape: BoxShape.circle, color: value ? AppColors.neonGreen : AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyan, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppText.body.copyWith(color: AppColors.textPrimary))),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    ),
  );
}
