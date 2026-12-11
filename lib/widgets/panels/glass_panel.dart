import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Rounded translucent panel with a fine neon edge.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.accent,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final edge = accent ?? AppColors.panelEdge;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.bgPanel.withValues(alpha: 0.92),
            AppColors.bgNavy.withValues(alpha: 0.92),
          ],
        ),
        border: Border.all(color: highlighted ? edge : edge.withValues(alpha: 0.55), width: highlighted ? 2 : 1.2),
        boxShadow: [
          if (highlighted) BoxShadow(color: edge.withValues(alpha: 0.35), blurRadius: 18),
          const BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
