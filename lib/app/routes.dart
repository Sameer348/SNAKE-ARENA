import 'package:flutter/material.dart';

/// Fade + slight zoom transition used between all screens.
Route<T> fadeRoute<T>(Widget page, {bool reducedMotion = false}) {
  return PageRouteBuilder<T>(
    transitionDuration: Duration(milliseconds: reducedMotion ? 120 : 320),
    reverseTransitionDuration: Duration(milliseconds: reducedMotion ? 100 : 240),
    pageBuilder: (context, a, b) => page,
    transitionsBuilder: (context, anim, sec, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      if (reducedMotion) return FadeTransition(opacity: curved, child: child);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(curved), child: child),
      );
    },
  );
}
