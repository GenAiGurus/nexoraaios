import 'package:flutter/material.dart';

/// Screen Breakpoint Helpers for Responsive Layouts
class ResponsiveHelper {
  static const double mobileMax = 849.0;
  static const double tabletMax = 1099.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width <= mobileMax;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w > mobileMax && w <= tabletMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width > tabletMax;

  static bool isWideDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1440.0;
}

/// Widget that builds different child layouts depending on screen width
class ResponsiveLayoutBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveLayoutBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= ResponsiveHelper.mobileMax) {
          return mobile;
        } else if (constraints.maxWidth <= ResponsiveHelper.tabletMax) {
          return tablet ?? desktop;
        } else {
          return desktop;
        }
      },
    );
  }
}
