import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/snake_skin.dart';

/// Draws a skin as a slithering snake. Used on the home, skin and game-over
/// screens and for the generated app icon.
class SnakePreview extends StatefulWidget {
  const SnakePreview({
    super.key,
    required this.skin,
    this.animate = true,
    this.segments = 22,
    this.amplitude = 0.22,
    this.locked = false,
  });

  final SnakeSkin skin;
  final bool animate;
  final int segments;
  final double amplitude;
  final bool locked;

  @override
  State<SnakePreview> createState() => _SnakePreviewState();
}

class _SnakePreviewState extends State<SnakePreview> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(SnakePreview old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: SnakePreviewPainter(
            skin: widget.skin,
            t: _c.value * 4,
            segments: widget.segments,
            amplitude: widget.amplitude,
            locked: widget.locked,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class SnakePreviewPainter extends CustomPainter {
  SnakePreviewPainter({
    required this.skin,
    required this.t,
    this.segments = 22,
    this.amplitude = 0.22,
    this.locked = false,
  });

  final SnakeSkin skin;
  final double t;
  final int segments;
  final double amplitude;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // Twice the nominal segments, tightly overlapped, for a smooth body.
    final n = segments * 2;
    final r = math.min(h * 0.16, w / (0.55 * (n - 1) + 3));
    final step = r * 0.55;
    final total = step * (n - 1);
    final x0 = w / 2 + total / 2;
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      final f = i / (n - 1);
      final x = x0 - i * step;
      final y = h / 2 + math.sin(f * math.pi * 2.2 - t * math.pi * 2) * h * amplitude * (0.35 + f * 0.65);
      pts.add(Offset(x, y));
    }
    final glow = Paint()
      ..color = skin.glowColor.withValues(alpha: locked ? 0.05 : 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.9);
    for (var i = 0; i < pts.length; i += 3) {
      canvas.drawCircle(pts[i], r * 1.4, glow);
    }
    final shadow = Paint()..color = const Color(0x88000000);
    for (var i = pts.length - 1; i >= 0; i--) {
      canvas.drawCircle(pts[i] + Offset(r * 0.08, r * 0.14), r * 1.12, shadow);
    }
    for (var i = pts.length - 1; i >= 0; i--) {
      final taper = i > pts.length - 10 ? 0.65 + 0.35 * (pts.length - 1 - i) / 9 : 1.0;
      var c = Color(skin.segmentColor(i ~/ 2, segments, t));
      if (locked) c = Color.lerp(c, const Color(0xFF2A3050), 0.8)!;
      final rr = r * taper * (i == 0 ? 1.12 : 1.0);
      final p = pts[i];
      canvas.drawCircle(
        p,
        rr,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            radius: 1.0,
            colors: [Color.lerp(c, Colors.white, 0.35)!, c, Color.lerp(c, Colors.black, 0.45)!],
            stops: const [0, 0.5, 1],
          ).createShader(Rect.fromCircle(center: p, radius: rr)),
      );
    }
    if (locked) return;
    // Eyes facing the direction of travel (toward +x).
    final head = pts[0];
    final dir = (pts[0] - pts[2]);
    final len = dir.distance == 0 ? 1.0 : dir.distance;
    final ux = dir.dx / len, uy = dir.dy / len;
    final er = r * 0.42;
    for (final s in const [-1.0, 1.0]) {
      final e = head + Offset(ux * r * 0.42 - uy * r * 0.5 * s, uy * r * 0.42 + ux * r * 0.5 * s);
      canvas.drawCircle(e, er, Paint()..color = Colors.white);
      canvas.drawCircle(e + Offset(ux * er * 0.38, uy * er * 0.38), er * 0.56, Paint()..color = skin.eyeColor);
      canvas.drawCircle(e + Offset(ux * er * 0.38 - er * 0.18, uy * er * 0.38 - er * 0.2), er * 0.18, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(SnakePreviewPainter old) => old.t != t || old.skin != skin || old.locked != locked;
}
