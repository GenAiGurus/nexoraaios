import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class NexoraBrandHeader extends StatefulWidget {
  final double logoSize;
  final bool isPhoneSelected;

  const NexoraBrandHeader({
    super.key,
    this.logoSize = 130,
    this.isPhoneSelected = false,
  });

  @override
  State<NexoraBrandHeader> createState() => _NexoraBrandHeaderState();
}

class _NexoraBrandHeaderState extends State<NexoraBrandHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final pulseScale = 1.0 + (math.sin(_glowController.value * math.pi) * 0.05);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Huge Logo with Triple Animated Glow Aura
            Transform.scale(
              scale: pulseScale,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Triple Glow Ring (Cyan -> Purple -> Pink)
                  Container(
                    width: widget.logoSize * 1.5,
                    height: widget.logoSize * 1.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          widget.isPhoneSelected
                              ? AppColors.softPink.withAlpha(140)
                              : AppColors.cyberCyan.withAlpha(140),
                          AppColors.neonPurple.withAlpha(90),
                          AppColors.softPink.withAlpha(50),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // Brand Image Logo
                  Image.asset(
                    'assets/logo/nexora_logo.png',
                    width: widget.logoSize,
                    height: widget.logoSize,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: widget.logoSize,
                        height: widget.logoSize,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.brandGradient,
                        ),
                        child: Icon(
                          Icons.bolt_rounded,
                          size: widget.logoSize * 0.5,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Large Title TEXORA
            Text(
              'NEXORA',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 6.0,
                foreground: Paint()
                  ..shader = AppColors.brandGradient.createShader(
                    const Rect.fromLTWH(0, 0, 300, 40),
                  ),
                shadows: [
                  BoxShadow(
                    color: AppColors.cyberCyan.withAlpha(100),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Subtitle Tagline
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Your ',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                Text(
                  'AI Companion',
                  style: TextStyle(
                    color: widget.isPhoneSelected ? AppColors.softPink : AppColors.cyberCyan,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  ' for Life',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
