import 'dart:math';
import 'package:flutter/material.dart';

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {

        return Stack(
          children: [

            Positioned(
              left: -180 +
                  sin(controller.value * pi * 2) * 120,
              top: -120,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withAlpha(38),
                ),
              ),
            ),

            Positioned(
              right: -180 +
                  cos(controller.value * pi * 2) * 100,
              bottom: -150,
              child: Container(
                width: 480,
                height: 480,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.pink.withAlpha(38),
                ),
              ),
            ),

            Positioned(
              left: 250,
              bottom: 120,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purple.withAlpha(25),
                ),
              ),
            ),

          ],
        );

      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}