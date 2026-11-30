import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/glass_decorations.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color? borderColor;
  final Color? fillColor;
  final List<BoxShadow>? shadows;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.borderColor,
    this.fillColor,
    this.shadows,
    this.padding,
    this.margin,
    this.blur = 15.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget container = Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: GlassDecorations.defaultGlass(
              borderRadius: borderRadius,
              borderColor: borderColor,
              fillColor: fillColor,
              shadows: shadows,
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: container,
      );
    }
    return container;
  }
}
