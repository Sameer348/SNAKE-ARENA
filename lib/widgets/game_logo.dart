import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Original wordmark: a gradient "SNAKE" over a tracked-out "ARENA".
class GameLogo extends StatelessWidget {
  const GameLogo({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Snake Arena',
      header: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'SNAKE',
                style: TextStyle(
                  fontSize: size,
                  fontWeight: FontWeight.w900,
                  letterSpacing: size * 0.08,
                  height: 1,
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = size * 0.12
                    ..color = AppColors.neonGreen.withValues(alpha: 0.25)
                    ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.15),
                ),
              ),
              ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  colors: [AppColors.neonGreen, AppColors.cyan],
                ).createShader(r),
                child: Text(
                  'SNAKE',
                  style: TextStyle(
                    fontSize: size,
                    fontWeight: FontWeight.w900,
                    letterSpacing: size * 0.08,
                    height: 1,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(size),
              const SizedBox(width: 10),
              ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  colors: [AppColors.cyan, AppColors.violet],
                ).createShader(r),
                child: Text(
                  'ARENA',
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: size * 0.28,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _bar(size),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(double size) => Container(
    width: size * 0.5,
    height: 3,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(2),
      gradient: const LinearGradient(colors: [AppColors.cyan, AppColors.violet]),
    ),
  );
}
