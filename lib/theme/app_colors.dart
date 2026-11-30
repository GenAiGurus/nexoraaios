import 'package:flutter/material.dart';

class AppColors {
  // Deep Universe Space Colors
  static const Color spaceDarkBg = Color(0xFF050816);
  static const Color spaceCardBg = Color(0xFF0D1127);
  static const Color spaceNavBg = Color(0xFF0A0E22);

  static const Color spaceLeftGalaxy = Color(0xFF081232);
  static const Color spaceRightNebula = Color(0xFF280726);

  // Premium NEXORA Colors
  static const Color cyberCyan = Color(0xFF33D6FF); // Primary Blue
  static const Color electricBlue = Color(0xFF33D6FF);
  static const Color neonPurple = Color(0xFF7B61FF); // Primary Purple
  static const Color accentLavender = Color(0xFFB084FF); // Accent Lavender
  static const Color softPink = Color(0xFFFF9FD6); // Accent Soft Pink
  static const Color deepMagenta = Color(0xFFB084FF);
  static const Color stellarAmber = Color(0xFFFFB703);
  static const Color emeraldGreen = Color(0xFF10B981);

  // Bot Specific Colors
  static const Color novaBlue = Color(0xFF33D6FF);
  static const Color pinkyPink = Color(0xFFFF9FD6);

  // VisionOS Glassmorphism Tokens
  static const Color glassWhite05 = Color(0x0DFFFFFF);
  static const Color glassWhite10 = Color(0x1AFFFFFF);
  static const Color glassWhite15 = Color(0x26FFFFFF);
  static const Color glassWhite20 = Color(0x33FFFFFF);

  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassBorderWhite = Color(0x33FFFFFF);
  static const Color glassBorderCyan = Color(0x6633D6FF);
  static const Color glassBorderPurple = Color(0x667B61FF);
  static const Color glassBorderPink = Color(0x66FF9FD6);

  // Text Tokens
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  // Glowing Gradients & Shadows
  static const LinearGradient brandGradient = LinearGradient(
    colors: [cyberCyan, neonPurple, softPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFF33D6FF), Color(0xFF7B61FF), Color(0xFFFF9FD6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const List<BoxShadow> cyanGlow = [
    BoxShadow(
      color: Color(0x6633D6FF),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static const List<BoxShadow> pinkGlow = [
    BoxShadow(
      color: Color(0x66FF9FD6),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];
}
