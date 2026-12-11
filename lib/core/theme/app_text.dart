import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography. Uses the platform font (SF Pro on iOS) with heavy weights
/// and wide tracking for an arcade feel; no font files are bundled.
abstract final class AppText {
  static const display = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    color: AppColors.textPrimary,
    height: 1.0,
  );
  static const title = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.6,
    color: AppColors.textPrimary,
  );
  static const heading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.0,
    color: AppColors.textPrimary,
  );
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.35,
  );
  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.6,
    color: AppColors.textSecondary,
  );
  static const number = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
