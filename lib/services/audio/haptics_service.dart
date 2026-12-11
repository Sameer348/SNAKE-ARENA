import 'package:flutter/services.dart';

/// Vibration feedback via iOS's built-in haptics (no permission needed).
class HapticsService {
  bool enabled = true;

  void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }

  void tick() {
    if (enabled) HapticFeedback.selectionClick();
  }
}
