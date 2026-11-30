// lib/widgets/responsive/responsive_helper.dart

import 'package:flutter/material.dart';

/// Helper class to determine device type based on screen width.
/// This mirrors the responsive approach used across the app (e.g., registration
/// and welcome screens). It provides convenient static getters that can be used
/// anywhere without needing to instantiate the class.
class ResponsiveHelper {
  ResponsiveHelper._(); // Prevent instantiation.

  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < 600;
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1024;
  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 1024;

  /// Returns a suitable max width for the glass‑card container based on the
  /// current breakpoint. This keeps the UI consistent with other screens.
  static double maxCardWidth(BuildContext context) {
    if (isMobile(context)) return 360;
    if (isTablet(context)) return 480;
    return 560; // desktop
  }
}
