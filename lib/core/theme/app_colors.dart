import 'package:flutter/material.dart';

/// Snake Arena's brand palette: deep navy, neon green, cyan and violet.
abstract final class AppColors {
  static const bgDeep = Color(0xFF050814);
  static const bgNavy = Color(0xFF0A1028);
  static const bgPanel = Color(0xFF111A3A);
  static const panelEdge = Color(0xFF243266);
  static const neonGreen = Color(0xFF39FF88);
  static const neonGreenDim = Color(0xFF1FB863);
  static const cyan = Color(0xFF2EE6FF);
  static const violet = Color(0xFF9B5CFF);
  static const magenta = Color(0xFFFF4FD8);
  static const gold = Color(0xFFFFC93C);
  static const danger = Color(0xFFFF4D6A);
  static const textPrimary = Color(0xFFF2F6FF);
  static const textSecondary = Color(0xFF8C9BC7);
  static const textMuted = Color(0xFF55618A);

  static const brandGradient = LinearGradient(
    colors: [neonGreen, cyan, violet],
  );
  static const playGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5BFFA0), Color(0xFF17C96B)],
  );
}
