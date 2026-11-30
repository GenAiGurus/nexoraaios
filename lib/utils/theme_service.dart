import 'package:flutter/material.dart';

class AppTheme {

  // Premium NEXORA Colors
  static const Color navy = Color(0xff050816);
  static const Color blue = Color(0xff33D6FF);
  static const Color cyan = Color(0xff33D6FF);
  static const Color indigo = Color(0xff7B61FF);
  static const Color violet = Color(0xffB084FF);
  static const Color pink = Color(0xffFF9FD6);

  // Glass
  static Color glass =
      Colors.white.withAlpha(20);

  static Color border =
      Colors.white24;

  // Radius
  static BorderRadius radius =
      BorderRadius.circular(22);

  // Main Gradient
  static const LinearGradient primaryGradient =
      LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      blue,
      indigo,
      violet,
      pink,
    ],
  );

  // Background Gradient
  static const LinearGradient backgroundGradient =
      LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xff050816),
      Color(0xff28195D),
      Color(0xffFF9FD6),
    ],
  );

  // Shadows
  static List<BoxShadow> glowBlue = [
    BoxShadow(
      color: cyan.withAlpha(90),
      blurRadius: 35,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> glowPink = [
    BoxShadow(
      color: pink.withAlpha(90),
      blurRadius: 35,
      spreadRadius: 2,
    ),
  ];
}