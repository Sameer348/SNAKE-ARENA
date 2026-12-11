// Renders Snake Arena's original app icon, launch emblem and promo
// feature graphic in code (no third-party artwork).
//
// Run: flutter test tool/render_assets_test.dart
// Output: build/brand/*.png  (tool/make_icons.py installs them in Xcode).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snake_arena/core/theme/app_colors.dart';

const _body = [Color(0xFF39FF88), Color(0xFF2EE6FF), Color(0xFF9B5CFF)];

Color _bodyColor(double f) {
  final p = f * (_body.length - 1);
  final i = p.floor().clamp(0, _body.length - 2);
  return Color.lerp(_body[i], _body[i + 1], p - i)!;
}

/// A coiled snake: tail in the middle, head at the outer end of a spiral.
void paintCoil(Canvas c, Offset center, double size, {double turns = 2.0}) {
  final pts = <Offset>[];
  final radii = <double>[];
  const n = 150;
  for (var i = 0; i < n; i++) {
    final f = i / (n - 1); // 0 = tail (centre), 1 = head (outside)
    final th = f * turns * 2 * math.pi;
    final r = size * (0.05 + 0.31 * f);
    pts.add(center + Offset(math.cos(th + 0.9), math.sin(th + 0.9)) * r);
    radii.add(size * (0.022 + 0.04 * math.pow(f, 0.7)));
  }
  // Glow.
  final glow = Paint()..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.035);
  for (var i = 0; i < n; i += 3) {
    glow.color = _bodyColor(i / n).withValues(alpha: 0.35);
    c.drawCircle(pts[i], radii[i] * 1.5, glow);
  }
  final shadow = Paint()..color = const Color(0x99000000);
  for (var i = 0; i < n; i++) {
    c.drawCircle(pts[i] + Offset(radii[i] * 0.1, radii[i] * 0.18), radii[i] * 1.08, shadow);
  }
  for (var i = 0; i < n; i++) {
    final col = _bodyColor(i / n);
    final r = radii[i] * (i == n - 1 ? 1.15 : 1);
    c.drawCircle(
      pts[i],
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: [Color.lerp(col, Colors.white, 0.45)!, col, Color.lerp(col, Colors.black, 0.35)!],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: pts[i], radius: r)),
    );
  }
  // Eyes.
  final head = pts.last;
  final dir = head - pts[n - 4];
  final u = dir / dir.distance;
  final perp = Offset(-u.dy, u.dx);
  final hr = radii.last * 1.15;
  for (final s in const [-1.0, 1.0]) {
    final e = head + u * hr * 0.35 + perp * hr * 0.48 * s;
    c.drawCircle(e, hr * 0.36, Paint()..color = Colors.white);
    c.drawCircle(e + u * hr * 0.13, hr * 0.2, Paint()..color = const Color(0xFF0A0F24));
    c.drawCircle(e + u * hr * 0.08 - Offset(hr * 0.06, hr * 0.07), hr * 0.07, Paint()..color = Colors.white);
  }
}

void paintBackground(Canvas c, Rect r, {bool grid = true}) {
  c.drawRect(
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.85,
        colors: const [Color(0xFF17265C), AppColors.bgNavy, AppColors.bgDeep],
        stops: const [0, 0.55, 1],
      ).createShader(r),
  );
  if (grid) {
    final g = Paint()
      ..color = const Color(0x1A39FF88)
      ..strokeWidth = r.shortestSide / 400;
    final step = r.shortestSide / 12;
    for (var x = r.left; x <= r.right; x += step) {
      c.drawLine(Offset(x, r.top), Offset(x, r.bottom), g);
    }
    for (var y = r.top; y <= r.bottom; y += step) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), g);
    }
  }
}

void paintOrbs(Canvas c, Rect r, int count, int seed, double scale) {
  final rnd = math.Random(seed);
  const cols = [AppColors.neonGreen, AppColors.cyan, AppColors.violet, AppColors.magenta, AppColors.gold];
  for (var i = 0; i < count; i++) {
    final p = Offset(r.left + rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height);
    final col = cols[i % cols.length];
    final s = scale * (0.6 + rnd.nextDouble() * 0.8);
    c.drawCircle(p, s * 2.6, Paint()..color = col.withValues(alpha: 0.25)..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 1.5));
    c.drawCircle(p, s, Paint()..color = col);
    c.drawCircle(p - Offset(s * 0.3, s * 0.3), s * 0.3, Paint()..color = Colors.white.withValues(alpha: 0.8));
  }
}

Future<void> save(String name, int w, int h, void Function(Canvas) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  final img = await rec.endRecording().toImage(w, h);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final f = File('build/brand/$name')..createSync(recursive: true);
  f.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render brand assets', (t) async {
    await t.runAsync(() async {
      // The test environment has no real fonts: load the system font (used
      // only to rasterise the promo text into a PNG; nothing is bundled).
      final loader = FontLoader('Brand')
        ..addFont(File('/System/Library/Fonts/SFNS.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
      await loader.load();
      // App icon (opaque, no transparency, iOS masks the corners).
      await save('icon_1024.png', 1024, 1024, (c) {
        const r = Rect.fromLTWH(0, 0, 1024, 1024);
        paintBackground(c, r);
        paintOrbs(c, const Rect.fromLTWH(60, 60, 904, 904), 9, 5, 16);
        c.drawCircle(
          const Offset(512, 512),
          440,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14
            ..color = AppColors.neonGreen.withValues(alpha: 0.55)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        paintCoil(c, const Offset(512, 520), 1024);
      });

      // Launch emblem (transparent over the navy storyboard background).
      for (final s in [1, 2, 3]) {
        await save('launch_${s}x.png', 200 * s, 200 * s, (c) => paintCoil(c, Offset(100.0 * s, 100.0 * s), 200.0 * s));
      }

      // Promo / feature graphic.
      await save('feature_graphic_1024x500.png', 1024, 500, (c) {
        const r = Rect.fromLTWH(0, 0, 1024, 500);
        paintBackground(c, r);
        paintOrbs(c, r, 26, 11, 7);
        paintCoil(c, const Offset(800, 250), 520);
        final title = TextPainter(
          text: const TextSpan(children: [
            TextSpan(text: 'SNAKE\n', style: TextStyle(fontFamily: 'Brand', fontSize: 104, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: AppColors.neonGreen, letterSpacing: 6, height: 0.95)),
            TextSpan(text: 'A R E N A', style: TextStyle(fontFamily: 'Brand', fontSize: 46, fontWeight: FontWeight.w900, color: AppColors.cyan, letterSpacing: 10)),
          ]),
          textDirection: TextDirection.ltr,
        )..layout();
        title.paint(c, const Offset(70, 110));
        final tag = TextPainter(
          text: const TextSpan(
            text: 'Offline neon snake battles · No ads · No tracking',
            style: TextStyle(fontFamily: 'Brand', fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFFB8C4EA)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tag.paint(c, const Offset(74, 380));
      });
    });
  });
}
