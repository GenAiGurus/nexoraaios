import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Living Universe Background - Flagship Cosmic Canvas
/// Renders 300+ twinkling stars, soft cotton-candy pink & deep blue nebula clouds,
/// organic smooth color blending, sparkles, shooting stars, and breathing scale.
class LivingUniverseBackground extends StatefulWidget {
  final Widget child;
  final int starCount;

  const LivingUniverseBackground({
    super.key,
    required this.child,
    this.starCount = 320,
  });

  @override
  State<LivingUniverseBackground> createState() => _LivingUniverseBackgroundState();
}

class _LivingUniverseBackgroundState extends State<LivingUniverseBackground>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _driftController;
  late AnimationController _twinkleController;
  late AnimationController _shootingStarController;

  Offset _mouseOffset = Offset.zero;

  @override
  void initState() {
    super.initState();

    // 1. Cosmic Breathing Controller (12-second smooth zoom in/out cycle)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    // 2. Nebula Cloud Drift Controller (25-second continuous cycle)
    _driftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    // 3. Twinkling & Sparkle Controller (3-second continuous wave)
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // 4. Shooting Star Controller (5-second periodic trigger)
    _shootingStarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _driftController.dispose();
    _twinkleController.dispose();
    _shootingStarController.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event, Size size) {
    final dx = (event.position.dx / size.width) - 0.5;
    final dy = (event.position.dy / size.height) - 0.5;
    setState(() {
      _mouseOffset = Offset(dx * 18, dy * 18);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return MouseRegion(
      onHover: (e) => _onHover(e, screenSize),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _breathingController,
          _driftController,
          _twinkleController,
          _shootingStarController,
        ]),
        builder: (context, child) {
          // Slow breathing zoom scale factor (1.00 -> 1.10)
          final breathScale = 1.0 + (_breathingController.value * 0.10);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Cosmic Living Canvas Layer
              Transform.scale(
                scale: breathScale,
                child: Transform.translate(
                  offset: _mouseOffset * -0.4,
                  child: CustomPaint(
                    size: screenSize,
                    painter: LivingUniversePainter(
                      driftProgress: _driftController.value,
                      twinkleProgress: _twinkleController.value,
                      breathProgress: _breathingController.value,
                      shootingStarProgress: _shootingStarController.value,
                      starCount: widget.starCount,
                    ),
                  ),
                ),
              ),

              // Foreground Screen Content Layer
              widget.child,
            ],
          );
        },
      ),
    );
  }
}

class LivingUniversePainter extends CustomPainter {
  final double driftProgress;
  final double twinkleProgress;
  final double breathProgress;
  final double shootingStarProgress;
  final int starCount;

  LivingUniversePainter({
    required this.driftProgress,
    required this.twinkleProgress,
    required this.breathProgress,
    required this.shootingStarProgress,
    required this.starCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // 1. Organic Cosmic Background Base (Deep Blue Galaxy blending into Soft Cotton-Candy Pink Nebula)
    final baseRect = Rect.fromLTWH(0, 0, width, height);

    final cosmicGradient = RadialGradient(
      center: Alignment(
        math.sin(driftProgress * math.pi * 2) * 0.2,
        math.cos(driftProgress * math.pi * 2) * 0.2,
      ),
      radius: 1.5,
      colors: const [
        Color(0xFF0A1128), // Deepest Space Void Center
        Color(0xFF0D1B3E), // Midnight Blue Galaxy
        Color(0xFF1E0E38), // Cosmic Amethyst Blend
        Color(0xFF330E30), // Soft Dreamy Pink-Purple Nebula Boundary
        Color(0xFF040612), // Outer Deep Space
      ],
      stops: const [0.0, 0.35, 0.65, 0.88, 1.0],
    );

    final bgPaint = Paint()..shader = cosmicGradient.createShader(baseRect);
    canvas.drawRect(baseRect, bgPaint);

    // 2. Soft Cotton-Candy Pink Nebula Clouds (Right) & Deep Blue Cosmic Clouds (Left)
    final cloudPaint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    // Left Galaxy - Deep Cyan & Electric Blue Nebula Clouds
    final leftCloudShift = math.sin(driftProgress * math.pi * 2) * 50;
    cloudPaint.color = AppColors.cyberCyan.withAlpha(28);
    canvas.drawCircle(Offset(width * 0.18 + leftCloudShift, height * 0.35), width * 0.35, cloudPaint);
    cloudPaint.color = const Color(0xFF1E3A8A).withAlpha(45);
    canvas.drawCircle(Offset(width * 0.12, height * 0.70 - leftCloudShift), width * 0.40, cloudPaint);

    // Right Galaxy - Soft Cotton-Candy Pink & Dreamy Lavender Nebula Clouds
    final rightCloudShift = math.cos(driftProgress * math.pi * 2) * 50;
    cloudPaint.color = const Color(0xFFFFB7D5).withAlpha(40); // Soft Cotton-Candy Pink
    canvas.drawCircle(Offset(width * 0.85 - rightCloudShift, height * 0.30), width * 0.38, cloudPaint);
    cloudPaint.color = const Color(0xFFC084FC).withAlpha(35); // Soft Cosmic Lavender
    canvas.drawCircle(Offset(width * 0.80 + rightCloudShift, height * 0.75), width * 0.42, cloudPaint);

    // 3. Render 300+ Twinkling Stars with Variable Sizes and Brightness
    final rand = math.Random(54321);
    for (int i = 0; i < starCount; i++) {
      final x = rand.nextDouble() * width;
      final y = rand.nextDouble() * height;

      // Organic color selection based on position (Blue galaxy left -> Soft Pink right)
      final colorRatio = x / width;
      final starColor = Color.lerp(
        AppColors.cyberCyan,
        const Color(0xFFFFB7D5),
        colorRatio,
      )!;

      final baseRadius = rand.nextDouble() * 2.2 + 0.5;
      final phase = rand.nextDouble() * math.pi * 2;
      final twinkleFactor = (math.sin((twinkleProgress * math.pi * 2) + phase) + 1) / 2;
      final alpha = (twinkleFactor * 190 + 65).toInt().clamp(0, 255);

      final starPaint = Paint()..color = starColor.withAlpha(alpha);
      canvas.drawCircle(Offset(x, y), baseRadius, starPaint);

      // Star Glow Aura for larger stars
      if (baseRadius > 2.0) {
        final auraPaint = Paint()
          ..color = starColor.withAlpha((alpha * 0.35).toInt())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawCircle(Offset(x, y), baseRadius * 2.8, auraPaint);
      }

      // Sparkles on selected bright stars
      if (i % 25 == 0 && twinkleFactor > 0.7) {
        final sparklePaint = Paint()
          ..color = Colors.white.withAlpha((twinkleFactor * 220).toInt())
          ..strokeWidth = 1.2;

        final len = baseRadius * 3.5;
        canvas.drawLine(Offset(x - len, y), Offset(x + len, y), sparklePaint);
        canvas.drawLine(Offset(x, y - len), Offset(x, y + len), sparklePaint);
      }
    }

    // 4. Shooting Stars across the Living Universe
    if (shootingStarProgress > 0.1 && shootingStarProgress < 0.75) {
      final progress = (shootingStarProgress - 0.1) / 0.65;
      final startX = width * 0.15 + (progress * width * 0.55);
      final startY = height * 0.08 + (progress * height * 0.35);

      final shootPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white,
            AppColors.cyberCyan.withAlpha(180),
            const Color(0xFFFFB7D5).withAlpha(0),
          ],
        ).createShader(Rect.fromPoints(
          Offset(startX, startY),
          Offset(startX - 90, startY - 50),
        ))
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX - 90, startY - 50),
        shootPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant LivingUniversePainter oldDelegate) => true;
}
