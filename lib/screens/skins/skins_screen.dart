import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/skins.dart';
import '../../models/snake_skin.dart';
import '../../models/unlock_rule.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/buttons/pressable.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';
import '../../widgets/snake_preview.dart';

class SkinsScreen extends StatefulWidget {
  const SkinsScreen({super.key});

  @override
  State<SkinsScreen> createState() => _SkinsScreenState();
}

class _SkinsScreenState extends State<SkinsScreen> {
  SnakeSkin? _focused;

  @override
  Widget build(BuildContext context) {
    final prog = AppScope.of(context).progression;
    return ScreenScaffold(
      title: 'Snake Skins',
      child: ListenableBuilder(
        listenable: prog,
        builder: (context, _) {
          final focused = _focused ?? prog.selectedSkin;
          final unlocked = prog.isSkinUnlocked(focused);
          final equipped = prog.settings.selectedSkin == focused.id;
          final rule = focused.unlock;
          final reduced = prog.settings.reducedMotion;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                child: GlassPanel(
                  accent: focused.glowColor,
                  highlighted: true,
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                  child: Column(
                    children: [
                      SizedBox(height: 110, width: double.infinity, child: SnakePreview(skin: focused, animate: !reduced, locked: !unlocked, segments: 22)),
                      Text(focused.name.toUpperCase(), style: AppText.heading.copyWith(color: unlocked ? focused.glowColor : AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        unlocked
                            ? '${_patternName(focused.pattern)}${focused.effect != SkinEffect.none ? ' · ${focused.effect.name} trail' : ''}'
                            : rule.describe(prog.achievementTitle(rule.achievementId)),
                        style: AppText.body.copyWith(fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                      if (!unlocked && rule.kind != UnlockKind.achievement) ...[
                        const SizedBox(height: 8),
                        _ProgressBar(value: rule.progress(prog.stats) / rule.target, color: focused.glowColor),
                        const SizedBox(height: 2),
                        Text('${rule.progress(prog.stats).clamp(0, rule.target)} / ${rule.target}', style: AppText.label.copyWith(fontSize: 10)),
                      ],
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 200,
                        child: NeonButton(
                          label: equipped ? 'EQUIPPED' : (unlocked ? 'EQUIP' : 'LOCKED'),
                          icon: equipped ? Icons.check_rounded : (unlocked ? Icons.touch_app_rounded : Icons.lock_rounded),
                          height: 46,
                          fontSize: 15,
                          color: unlocked ? AppColors.neonGreen : AppColors.textMuted,
                          onTap: unlocked && !equipped ? () => prog.selectSkin(focused) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Text('COLLECTION', style: AppText.label),
                    const Spacer(),
                    Text('${prog.unlockedSkins.length} / ${kSkins.length} UNLOCKED', style: AppText.label.copyWith(color: AppColors.neonGreen)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) => GridView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: c.maxWidth > 600 ? 5 : 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: kSkins.length,
                    itemBuilder: (context, i) {
                      final skin = kSkins[i];
                      final open = prog.isSkinUnlocked(skin);
                      final isFocused = skin.id == focused.id;
                      final isEquipped = skin.id == prog.settings.selectedSkin;
                      return Pressable(
                        semanticLabel: '${skin.name}${open ? '' : ', locked'}${isEquipped ? ', equipped' : ''}',
                        onTap: () {
                          setState(() => _focused = skin);
                          if (open && !isEquipped) prog.selectSkin(skin);
                        },
                        child: GlassPanel(
                          radius: 16,
                          padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                          accent: isFocused ? skin.glowColor : null,
                          highlighted: isFocused,
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    SnakePreview(skin: skin, animate: false, segments: 11, amplitude: 0.18, locked: !open),
                                    if (!open) const Center(child: Icon(Icons.lock_rounded, color: AppColors.textSecondary, size: 22)),
                                    if (isEquipped)
                                      const Align(
                                        alignment: Alignment.topRight,
                                        child: Icon(Icons.check_circle_rounded, color: AppColors.neonGreen, size: 18),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                skin.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.label.copyWith(fontSize: 10, color: open ? AppColors.textPrimary : AppColors.textMuted, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _patternName(SkinPattern p) => switch (p) {
    SkinPattern.solid => 'Solid scales',
    SkinPattern.stripes => 'Striped',
    SkinPattern.bands => 'Banded',
    SkinPattern.gradient => 'Gradient',
    SkinPattern.rainbow => 'Shifting spectrum',
    SkinPattern.dotted => 'Spotted',
    SkinPattern.pulse => 'Pulsing',
    SkinPattern.split => 'Two-tone',
  };
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      width: 220,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: AppColors.panelEdge),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: color)),
      ),
    );
  }
}
