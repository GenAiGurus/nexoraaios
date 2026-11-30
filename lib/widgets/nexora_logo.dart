import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// NEXORA Brand Logo - Animated AI Core
///
/// Dynamic responsive sizing:
///   phone 140-170, tablet 180-240, laptop 260-320, desktop 320-380, large 400+
///
/// Animations (all disposed, 60fps):
///   - Breathing / pulse scale
///   - Energy ripple rings expanding outward
///   - Rotating light rays behind the core
///   - Magnetic hover attraction toward cursor
///   - Triple glow (blue, purple, pink)
class NexoraLogoWidget extends StatefulWidget {
  final double? size;
  final bool showGlow;
  final bool showText;
  final String? tagline;
  final bool isInteractive;

  const NexoraLogoWidget({
    super.key,
    this.size,
    this.showGlow = true,
    this.showText = false,
    this.tagline,
    this.isInteractive = true,
  });

  @override
  State<NexoraLogoWidget> createState() => _NexoraLogoWidgetState();
}

class _NexoraLogoWidgetState extends State<NexoraLogoWidget>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _rippleController;
  late AnimationController _raysController;

  Offset _cursorOffset = Offset.zero;

  /// Responsive logo size based on screen width (unless explicitly provided).
  double _getResponsiveSize(BuildContext context) {
    if (widget.size != null) return widget.size!;
    final width = MediaQuery.of(context).size.width;
    if (width >= 1800) return 430.0; // Large monitors 400+
    if (width >= 1440) return 400.0; // Large desktop 400+
    if (width >= 1200)
      return (width * 0.28).clamp(320.0, 380.0); // Desktop 320-380
    if (width >= 900)
      return (width * 0.30).clamp(260.0, 320.0); // Laptop 260-320
    if (width >= 600)
      return (width * 0.32).clamp(180.0, 240.0); // Tablet 180-240
    return (width * 0.42).clamp(140.0, 170.0); // Phone 140-170
  }

  @override
  void initState() {
    super.initState();

    // 1. Breathing / Pulse (2.4s smooth reverse oscillation)
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    // 2. Energy Ripple (3.2s continuous wave)
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    // 3. Light Rays (16s slow continuous rotation)
    _raysController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _breathController.dispose();
    _rippleController.dispose();
    _raysController.dispose();
    super.dispose();
  }

  void _onHover(PointerHoverEvent event, double size) {
    if (!widget.isInteractive) return;
    final center = size / 2;
    final dx = ((event.localPosition.dx - center) / center)
        .clamp(-1.0, 1.0)
        .toDouble();
    final dy = ((event.localPosition.dy - center) / center)
        .clamp(-1.0, 1.0)
        .toDouble();
    setState(() => _cursorOffset = Offset(dx, dy));
  }

  @override
  Widget build(BuildContext context) {
    final size = _getResponsiveSize(context);

    return MouseRegion(
      onHover: (e) => _onHover(e, size),
      onExit: (_) {
        if (widget.isInteractive) setState(() => _cursorOffset = Offset.zero);
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _breathController,
          _rippleController,
          _raysController,
        ]),
        builder: (context, child) {
          final breath = _breathController.value;
          final scale = 1.0 + (breath * 0.05);
          final rippleProgress = _rippleController.value;
          final rayAngle = _raysController.value * math.pi * 2;

          // Magnetic attraction: lateral tilt/skew toward cursor.
          final magnetDx = _cursorOffset.dx * 6.0;
          final magnetDy = _cursorOffset.dy * 6.0;
          final skew = _cursorOffset.dx * 0.06;
          final tilt = _cursorOffset.dy * 0.06;

          return Transform.translate(
            offset: Offset(magnetDx, magnetDy),
            child: Transform.rotate(
              angle: tilt,
              child: Transform(
                transform: Matrix4.skewX(skew),
                alignment: Alignment.center,
                child: Transform.scale(
                  scale: scale,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Rotating Light Rays behind the core
                      if (widget.showGlow)
                        Transform.rotate(
                          angle: rayAngle,
                          child: CustomPaint(
                            size: Size(size * 1.5, size * 1.5),
                            painter: _LightRaysPainter(
                              color: AppColors.cyberCyan,
                              count: 12,
                            ),
                          ),
                        ),

                      // Energy ripple rings expanding outward
                      if (widget.showGlow)
                        _buildRippleRing(
                          size,
                          rippleProgress,
                          0.0,
                          AppColors.cyberCyan,
                        ),
                      if (widget.showGlow)
                        _buildRippleRing(
                          size,
                          (rippleProgress + 0.4) % 1.0,
                          0.15,
                          AppColors.neonPurple,
                        ),
                      if (widget.showGlow)
                        _buildRippleRing(
                          size,
                          (rippleProgress + 0.8) % 1.0,
                          0.10,
                          AppColors.softPink,
                        ),

                      // Triple Glow behind logo
                      if (widget.showGlow)
                        Container(
                          width: size * 1.3,
                          height: size * 1.3,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.cyberCyan.withAlpha(90),
                                AppColors.neonPurple.withAlpha(70),
                                AppColors.softPink.withAlpha(40),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),

                      // Primary Logo Image
                      Image.asset(
                        'assets/logo/nexora_logo.png',
                        width: size,
                        height: size,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: size,
                            height: size,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.cyberCyan,
                                  AppColors.neonPurple,
                                  AppColors.softPink,
                                ],
                              ),
                            ),
                            child: Icon(
                              Icons.bolt,
                              size: size * 0.5,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        child: widget.showText ? _buildTextBlock(size) : null,
      ),
    );
  }

  Widget _buildRippleRing(
    double size,
    double progress,
    double offsetFactor,
    Color color,
  ) {
    final visible = progress < 0.6;
    if (!visible) return const SizedBox.shrink();
    final ringSize = size * (1.0 + progress * 0.9);
    final opacity = (1.0 - (progress / 0.6)).clamp(0.0, 1.0);

    return Container(
      width: ringSize,
      height: ringSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withAlpha((opacity * 160).toInt()),
          width: 2.0 - (progress * 1.5),
        ),
      ),
    );
  }

  Widget _buildTextBlock(double size) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Text(
          'NEXORA',
          style: TextStyle(
            fontSize: size * 0.3,
            fontWeight: FontWeight.w900,
            letterSpacing: 4.0,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [
                  AppColors.cyberCyan,
                  AppColors.softPink,
                  AppColors.neonPurple,
                ],
              ).createShader(Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
          ),
        ),
        if (widget.tagline != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.tagline!,
            style: TextStyle(
              fontSize: size * 0.12,
              color: AppColors.textSecondary,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

/// Paints rotating light rays in a starburst pattern behind the logo core.
class _LightRaysPainter extends CustomPainter {
  final Color color;
  final int count;

  _LightRaysPainter({required this.color, required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [color.withAlpha(40), color.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));

    for (int i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2;
      final dx = math.cos(angle);
      final dy = math.sin(angle);
      final outer = Offset(
        center.dx + dx * maxRadius,
        center.dy + dy * maxRadius,
      );
      final inner = Offset(
        center.dx + dx * maxRadius * 0.35,
        center.dy + dy * maxRadius * 0.35,
      );
      canvas.drawLine(inner, outer, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightRaysPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.count != count;
}

