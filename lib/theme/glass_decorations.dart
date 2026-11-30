import 'package:flutter/material.dart';

import 'app_colors.dart';

class GlassDecorations {
  static BoxDecoration defaultGlass({
    double borderRadius = 20,
    Color? borderColor,
    Color? fillColor,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: fillColor ?? AppColors.glassWhite10,
      border: Border.all(
        color: borderColor ?? AppColors.glassBorder,
        width: 1.2,
      ),
      boxShadow: shadows ??
          [
            BoxShadow(
              color: Colors.black.withAlpha(90),
              blurRadius: 24,
              spreadRadius: -4,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: AppColors.cyberCyan.withAlpha(20),
              blurRadius: 16,
              spreadRadius: -6,
            ),
          ],
    );
  }

  static BoxDecoration glowingGlass({
    double borderRadius = 24,
    required Color glowColor,
    Color? fillColor,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: fillColor ?? AppColors.glassWhite15,
      border: Border.all(
        color: glowColor.withAlpha(120),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: glowColor.withAlpha(60),
          blurRadius: 25,
          spreadRadius: 2,
        ),
        BoxShadow(
          color: Colors.black.withAlpha(120),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static BoxDecoration gradientGlass({
    double borderRadius = 24,
    required List<Color> colors,
    Color? borderColor,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
      border: Border.all(
        color: borderColor ?? AppColors.glassBorder,
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(100),
          blurRadius: 20,
          spreadRadius: -2,
        ),
      ],
    );
  }
}
