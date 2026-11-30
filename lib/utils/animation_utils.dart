import 'package:flutter/material.dart';

/// Animation Constants & Utility Helpers for NEXORA
class AnimationUtils {
  // Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration cosmicBreath = Duration(seconds: 12);
  static const Duration cosmicDrift = Duration(seconds: 25);
  static const Duration starTwinkle = Duration(seconds: 3);

  // Curves
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothSpring = Curves.fastOutSlowIn;
  static const Curve visionOSCurve = Curves.easeInOutCubic;

  /// Floating animation builder wrapper
  static Widget floatingMotion({
    required Animation<double> animation,
    required Widget child,
    double dyOffset = 12.0,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, childWidget) {
        final offset = (animation.value - 0.5) * 2 * dyOffset;
        return Transform.translate(
          offset: Offset(0, offset),
          child: childWidget,
        );
      },
      child: child,
    );
  }

  /// Pulsing glow opacity wrapper
  static Widget pulsingGlow({
    required Animation<double> animation,
    required Widget child,
    double minOpacity = 0.5,
    double maxOpacity = 1.0,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, childWidget) {
        final opacity = minOpacity + (animation.value * (maxOpacity - minOpacity));
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: childWidget,
        );
      },
      child: child,
    );
  }
}
