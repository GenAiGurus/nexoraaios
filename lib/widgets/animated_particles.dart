import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedParticles extends StatefulWidget {
  const AnimatedParticles({super.key});

  @override
  State<AnimatedParticles> createState() => _AnimatedParticlesState();
}

class _AnimatedParticlesState extends State<AnimatedParticles>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {

    final random = Random();

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {

        return Stack(
          children: List.generate(40, (index) {

            double left =
                random.nextDouble() * MediaQuery.of(context).size.width;

            double top =
                random.nextDouble() * MediaQuery.of(context).size.height;

            return Positioned(
              left: left,
              top: top - controller.value * 120,
              child: Container(
                width: random.nextDouble() * 5 + 2,
                height: random.nextDouble() * 5 + 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.cyanAccent.withAlpha(178),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withAlpha(128),
                      blurRadius: 10,
                    )
                  ],
                ),
              ),
            );
          }),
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