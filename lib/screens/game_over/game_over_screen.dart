import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../services/audio/audio_service.dart';
import '../../services/progression/progression_service.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/indicators/stat_tile.dart';
import '../../widgets/menu_background.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/snake_preview.dart';
import '../gameplay/gameplay_screen.dart';
import '../home/home_screen.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key, required this.summary});

  final GameOverSummary summary;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  late final AnimationController _count = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void initState() {
    super.initState();
    _enter.forward();
    _count.forward();
    final s = widget.summary;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = AppScope.of(context);
      final reduced = app.progression.settings.reducedMotion;
      if (s.newBest && !reduced) _confetti.forward();
      if (s.newBest || s.newAchievements.isNotEmpty) {
        Future<void>.delayed(const Duration(milliseconds: 600), () => app.audio.play(Sfx.achievement));
      }
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _confetti.dispose();
    _count.dispose();
    super.dispose();
  }

  Widget _stagger(int i, Widget child) {
    final start = (i * 0.08).clamp(0.0, 0.6);
    final anim = CurvedAnimation(parent: _enter, curve: Interval(start, (start + 0.4).clamp(0, 1), curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: anim,
      builder: (context, c) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, 24 * (1 - anim.value)), child: c),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = widget.summary;
    final r = s.result;
    final prog = app.progression;
    final skin = prog.selectedSkin;
    final reduced = prog.settings.reducedMotion;
    final title = switch (r.mode) {
      GameMode.practice => 'SESSION OVER',
      GameMode.timeChallenge => "TIME'S UP!",
      _ => 'GAME OVER',
    };
    final unlocks = <Widget>[
      for (final a in s.newAchievements) _UnlockRow(icon: a.icon, title: a.title, subtitle: 'Achievement unlocked', color: AppColors.gold),
      for (final k in s.newSkins) _UnlockRow(icon: Icons.palette_rounded, title: k.name, subtitle: 'New skin unlocked', color: k.glowColor),
      for (final a in s.newArenas) _UnlockRow(icon: Icons.public_rounded, title: a.name, subtitle: 'New arena unlocked', color: a.border),
      for (final c in s.completedChallenges) _UnlockRow(icon: Icons.today_rounded, title: c.title, subtitle: 'Daily challenge complete', color: AppColors.magenta),
    ];

    return Scaffold(
      body: MenuBackground(
        animate: !reduced,
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    children: [
                      _stagger(0, Text(title, textAlign: TextAlign.center, style: AppText.display.copyWith(fontSize: 36, color: r.mode.accent))),
                      const SizedBox(height: 4),
                      _stagger(0, Text('${r.mode.title} · ${r.difficulty.title}', textAlign: TextAlign.center, style: AppText.body)),
                      if (r.died && r.mode != GameMode.practice)
                        _stagger(
                          0,
                          Text(
                            r.hitWall ? 'Hit the arena wall' : (r.killedBy != null ? 'Eliminated by ${r.killedBy}' : 'Crashed'),
                            textAlign: TextAlign.center,
                            style: AppText.body.copyWith(color: AppColors.danger, fontWeight: FontWeight.w700),
                          ),
                        ),
                      const SizedBox(height: 16),
                      _stagger(
                        1,
                        GlassPanel(
                          accent: s.newBest ? AppColors.gold : r.mode.accent,
                          highlighted: s.newBest,
                          child: Column(
                            children: [
                              if (s.newBest)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(colors: [AppColors.gold, Color(0xFFFF9A3C)]),
                                  ),
                                  child: Text('★ NEW PERSONAL BEST ★', style: AppText.label.copyWith(color: AppColors.bgDeep)),
                                ),
                              Text('FINAL SCORE', style: AppText.label),
                              AnimatedBuilder(
                                animation: _count,
                                builder: (context, _) => Text(
                                  formatNumber((r.score * Curves.easeOut.transform(_count.value)).round()),
                                  style: AppText.display.copyWith(fontSize: 54, color: s.newBest ? AppColors.gold : AppColors.textPrimary),
                                ),
                              ),
                              Text('Best ${formatNumber(prog.stats.bestScore)}', style: AppText.body),
                              const SizedBox(height: 6),
                              SizedBox(height: 70, child: SnakePreview(skin: skin, animate: !reduced, segments: 16)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        2,
                        GlassPanel(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: StatTile(label: 'Length', value: '${r.maxLength}', icon: Icons.straighten_rounded, color: AppColors.neonGreen)),
                                  Expanded(child: StatTile(label: 'Survived', value: formatDuration(r.survivalSeconds), icon: Icons.timer_rounded, color: AppColors.cyan)),
                                  Expanded(child: StatTile(label: 'Top rank', value: r.bestRank == 0 ? '—' : '#${r.bestRank}', icon: Icons.leaderboard_rounded, color: AppColors.gold)),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(child: StatTile(label: 'Orbs', value: formatNumber(r.foodEaten), icon: Icons.bubble_chart_rounded, color: AppColors.violet)),
                                  Expanded(child: StatTile(label: 'Eliminations', value: '${r.kills}', icon: Icons.bolt_rounded, color: AppColors.danger)),
                                  Expanded(
                                    child: StatTile(
                                      label: r.mode == GameMode.survival ? 'Wave' : 'Crashes',
                                      value: r.mode == GameMode.survival ? '${r.wave}' : '${r.crashes}',
                                      icon: r.mode == GameMode.survival ? Icons.waves_rounded : Icons.car_crash_rounded,
                                      color: AppColors.magenta,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (unlocks.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _stagger(3, GlassPanel(accent: AppColors.gold, padding: const EdgeInsets.all(12), child: Column(children: unlocks))),
                      ],
                      const SizedBox(height: 20),
                      _stagger(
                        4,
                        NeonButton(
                          label: 'PLAY AGAIN',
                          icon: Icons.replay_rounded,
                          onTap: () => startGame(context, r.mode, replace: true),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        5,
                        NeonButton(
                          label: 'HOME',
                          icon: Icons.home_rounded,
                          filled: false,
                          color: AppColors.cyan,
                          onTap: () => Navigator.of(context).pushAndRemoveUntil(
                            fadeRoute<void>(const HomeScreen(), reducedMotion: reduced),
                            (_) => false,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (s.newBest && !reduced)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confetti,
                  builder: (context, _) => CustomPaint(painter: _ConfettiPainter(_confetti.value), size: Size.infinite),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnlockRow extends StatelessWidget {
  const _UnlockRow({required this.icon, required this.title, required this.subtitle, required this.color});

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18), border: Border.all(color: color)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.heading.copyWith(fontSize: 15)),
                Text(subtitle.toUpperCase(), style: AppText.label.copyWith(fontSize: 9, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;

  static final _pieces = List.generate(90, (i) {
    final r = math.Random(i * 17 + 3);
    return (r.nextDouble(), r.nextDouble() * 0.6, r.nextDouble(), r.nextInt(5));
  });
  static const _cols = [AppColors.neonGreen, AppColors.cyan, AppColors.violet, AppColors.gold, AppColors.magenta];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final p = Paint();
    for (final c in _pieces) {
      final x = c.$1 * size.width + math.sin(t * 12 + c.$3 * 20) * 24;
      final y = -20 + (t * (1.1 + c.$3) - c.$2) * size.height * 1.2;
      if (y < -20 || y > size.height) continue;
      p.color = _cols[c.$4].withValues(alpha: (1 - t).clamp(0, 1));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 10 * (c.$3 - 0.5) * 4);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -3, 10, 6), const Radius.circular(2)), p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
