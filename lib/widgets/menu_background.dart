import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Animated neon backdrop for menus: soft grid and drifting glow orbs.
class MenuBackground extends StatefulWidget {
  const MenuBackground({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  State<MenuBackground> createState() => _MenuBackgroundState();
}

class _MenuBackgroundState extends State<MenuBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 30));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(painter: _BgPainter(_c.value * 30)),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.t);
  final double t;

  static final _orbs = List.generate(18, (i) {
    final r = math.Random(i * 31 + 7);
    return (r.nextDouble(), r.nextDouble(), r.nextDouble(), i % 4);
  });

  static const _cols = [AppColors.neonGreen, AppColors.cyan, AppColors.violet, AppColors.magenta];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 1.2,
          colors: [Color(0xFF13204A), AppColors.bgNavy, AppColors.bgDeep],
          stops: [0, 0.45, 1],
        ).createShader(rect),
    );
    final grid = Paint()
      ..color = const Color(0x0F39FF88)
      ..strokeWidth = 1;
    const g = 36.0;
    final off = (t * 8) % g;
    for (var x = -g + off; x < size.width + g; x += g) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = -g + off; y < size.height + g; y += g) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (final o in _orbs) {
      final x = (o.$1 * size.width + math.sin(t * 0.3 + o.$3 * 9) * 30) % size.width;
      final y = (o.$2 * size.height - t * (6 + o.$3 * 10)) % size.height;
      final c = _cols[o.$4];
      final r = 3 + o.$3 * 4;
      canvas.drawCircle(
        Offset(x, y),
        r * 3.2,
        Paint()
          ..color = c.withValues(alpha: 0.16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(Offset(x, y), r * 0.7, Paint()..color = c.withValues(alpha: 0.8));
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}
