import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/arenas.dart';
import '../../models/arena_theme.dart';
import '../../services/app_services.dart';
import '../../widgets/buttons/pressable.dart';
import '../../widgets/panels/glass_panel.dart';
import '../../widgets/screen_scaffold.dart';

class ArenaScreen extends StatelessWidget {
  const ArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prog = AppScope.of(context).progression;
    return ScreenScaffold(
      title: 'Arenas',
      child: ListenableBuilder(
        listenable: prog,
        builder: (context, _) => LayoutBuilder(
          builder: (context, c) => GridView.builder(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: c.maxWidth > 600 ? 3 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: kArenas.length,
            itemBuilder: (context, i) {
              final a = kArenas[i];
              final open = prog.isArenaUnlocked(a);
              final selected = prog.settings.selectedArena == a.id;
              return Pressable(
                onTap: open && !selected ? () => prog.selectArena(a) : (open ? () {} : null),
                semanticLabel: '${a.name}${open ? '' : ', locked'}${selected ? ', selected' : ''}',
                child: GlassPanel(
                  padding: const EdgeInsets.all(8),
                  radius: 18,
                  accent: a.border,
                  highlighted: selected,
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(painter: ArenaThumbPainter(a, locked: !open)),
                              if (!open) const Center(child: Icon(Icons.lock_rounded, color: AppColors.textSecondary, size: 30)),
                              if (selected)
                                const Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.check_circle_rounded, color: AppColors.neonGreen),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(a.name.toUpperCase(), style: AppText.label.copyWith(color: open ? a.border : AppColors.textMuted, fontSize: 12)),
                      const SizedBox(height: 2),
                      Text(
                        open ? (selected ? 'Selected' : 'Tap to select') : a.unlock.describe(prog.achievementTitle(a.unlock.achievementId)),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: AppText.body.copyWith(fontSize: 11, height: 1.2),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Static miniature of an arena theme for selection cards.
class ArenaThumbPainter extends CustomPainter {
  ArenaThumbPainter(this.a, {this.locked = false});
  final ArenaTheme a;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = RadialGradient(colors: [a.bgInner, a.bgOuter], radius: 0.9).createShader(rect),
    );
    final grid = Paint()
      ..color = a.grid.withValues(alpha: (a.grid.a * 2.5).clamp(0, 1))
      ..strokeWidth = 1;
    const g = 16.0;
    if (a.gridStyle == GridStyle.dots) {
      for (var x = g / 2; x < size.width; x += g) {
        for (var y = g / 2; y < size.height; y += g) {
          canvas.drawCircle(Offset(x, y), 1.2, grid);
        }
      }
    } else {
      for (var x = 0.0; x < size.width; x += g) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      }
      for (var y = 0.0; y < size.height; y += g) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
      }
    }
    final rnd = math.Random(a.id.hashCode);
    for (var i = 0; i < 14; i++) {
      final c = a.foodColors[i % a.foodColors.length];
      final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
      canvas.drawCircle(p, 6, Paint()..color = c.withValues(alpha: 0.25)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      canvas.drawCircle(p, 2.6, Paint()..color = c);
    }
    canvas.drawCircle(
      Offset(size.width * 1.1, size.height * 1.15),
      size.width * 0.75,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = a.border,
    );
    if (locked) canvas.drawRect(rect, Paint()..color = const Color(0xAA050814));
  }

  @override
  bool shouldRepaint(ArenaThumbPainter old) => old.a != a || old.locked != locked;
}
