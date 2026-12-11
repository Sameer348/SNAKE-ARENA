import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'pressable.dart';

/// Primary pill button with a gradient fill and glow.
class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.neonGreen,
    this.height = 58,
    this.filled = true,
    this.fontSize = 18,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final double height;
  final bool filled;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? const Color(0xFF04110A) : color;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: filled
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(color, Colors.white, 0.25)!, color, Color.lerp(color, Colors.black, 0.25)!],
                  stops: const [0, 0.5, 1],
                )
              : null,
          color: filled ? null : AppColors.bgPanel.withValues(alpha: 0.85),
          border: Border.all(color: filled ? Colors.white.withValues(alpha: 0.35) : color.withValues(alpha: 0.7), width: 1.5),
          boxShadow: [BoxShadow(color: color.withValues(alpha: filled ? 0.45 : 0.18), blurRadius: 20, spreadRadius: -2)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: fontSize + 6),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: fontSize, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round icon button used in headers and the HUD.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 48,
    this.color = AppColors.textPrimary,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.bgPanel.withValues(alpha: 0.85),
          border: Border.all(color: AppColors.panelEdge, width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}
