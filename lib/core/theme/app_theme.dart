import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bgDeep,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.neonGreen,
      secondary: AppColors.cyan,
      tertiary: AppColors.violet,
      surface: AppColors.bgPanel,
      error: AppColors.danger,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.neonGreen,
      inactiveTrackColor: AppColors.panelEdge,
      thumbColor: AppColors.textPrimary,
      overlayColor: Color(0x3339FF88),
      trackHeight: 6,
    ),
  );
}
