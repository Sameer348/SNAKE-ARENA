import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../game/engine/game_controller.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/neon_button.dart';
import '../../widgets/indicators/stat_tile.dart';

/// In-game overlay: score, length, best, rank, leaderboard, mode/timer,
/// pause button and event banners. Rebuilds only on HUD snapshots.
class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.controller, required this.onPause});

  final GameController controller;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final best = AppScope.of(context).progression.stats.bestScore;
    final mode = controller.mode;
    return SafeArea(
      child: IgnorePointer(
        ignoring: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ValueListenableBuilder<HudState>(
                valueListenable: controller.hud,
                builder: (context, h, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RoundIconButton(icon: Icons.pause_rounded, size: 44, onTap: onPause, semanticLabel: 'Pause'),
                    const SizedBox(width: 8),
                    Flexible(child: _ScorePanel(h: h, best: best, mode: mode)),
                    const SizedBox(width: 8),
                    _Leaderboard(h: h),
                  ],
                ),
              ),
            ),
            // Event banner.
            Align(
              alignment: const Alignment(0, -0.42),
              child: IgnorePointer(
                child: ValueListenableBuilder<String?>(
                  valueListenable: controller.banner,
                  builder: (context, text, _) => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: ScaleTransition(scale: Tween(begin: 0.7, end: 1.0).animate(a), child: child),
                    ),
                    child: text == null
                        ? const SizedBox.shrink()
                        : Container(
                            key: ValueKey(text),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: const Color(0xAA050814),
                              border: Border.all(color: mode.accent.withValues(alpha: 0.7)),
                            ),
                            child: Text(text, style: AppText.heading.copyWith(color: mode.accent, letterSpacing: 2)),
                          ),
                  ),
                ),
              ),
            ),
            // Respawn countdown.
            Center(
              child: IgnorePointer(
                child: ValueListenableBuilder<HudState>(
                  valueListenable: controller.hud,
                  builder: (context, h, _) => h.respawnIn > 0
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('RESPAWNING', style: AppText.label.copyWith(color: AppColors.textPrimary)),
                            Text(h.respawnIn.ceil().toString(), style: AppText.display.copyWith(color: mode.accent)),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel({required this.h, required this.best, required this.mode});

  final HudState h;
  final int best;
  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final timer = h.timeLeft;
    String modeLine = mode.title.toUpperCase();
    if (timer != null) modeLine = '$modeLine · ${formatDuration(timer + 0.99)}';
    if (h.wave > 0) modeLine = '$modeLine · ${mode == GameMode.survival ? 'WAVE' : 'LVL'} ${h.wave}';
    final urgent = timer != null && timer <= 10;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0x99050814),
        border: Border.all(color: AppColors.panelEdge.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            modeLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(fontSize: 10, color: urgent ? AppColors.danger : mode.accent),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatNumber(h.score), style: AppText.number.copyWith(fontSize: 26, color: AppColors.textPrimary)),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'LEN ${h.length}  ·  #${h.rank}/${h.total}  ·  BEST ${formatNumber(best)}',
              style: AppText.label.copyWith(fontSize: 10, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({required this.h});
  final HudState h;

  @override
  Widget build(BuildContext context) {
    final playerInTop = h.leaders.any((l) => l.isPlayer);
    return Container(
      width: 140,
      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0x99050814),
        border: Border.all(color: AppColors.panelEdge.withValues(alpha: 0.7)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('LEADERBOARD', style: AppText.label.copyWith(fontSize: 9, color: AppColors.cyan)),
          const SizedBox(height: 3),
          for (var i = 0; i < h.leaders.length; i++) _row(i + 1, h.leaders[i].name, h.leaders[i].length, h.leaders[i].isPlayer, h.leaders[i].color),
          if (!playerInTop && h.length > 0) ...[
            const Text('···', style: TextStyle(color: AppColors.textMuted, fontSize: 9, height: 1)),
            _row(h.rank, 'You', h.length, true, AppColors.neonGreen),
          ],
        ],
      ),
    );
  }

  Widget _row(int rank, String name, int len, bool me, Color c) {
    final style = TextStyle(
      fontSize: 11,
      fontWeight: me ? FontWeight.w900 : FontWeight.w600,
      color: me ? AppColors.neonGreen : AppColors.textPrimary.withValues(alpha: 0.85),
      height: 1.45,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        SizedBox(width: 20, child: Text('$rank', maxLines: 1, softWrap: false, style: style.copyWith(color: AppColors.textMuted, fontSize: 10))),
        Container(width: 6, height: 6, margin: const EdgeInsets.only(right: 5), decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
        Text('$len', style: style),
      ],
    );
  }
}
