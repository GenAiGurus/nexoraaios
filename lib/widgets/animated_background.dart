import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget glowingCircle(
      double size,
      Color color,
      double left,
      double top,
      ) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: left + sin(_controller.value * 2 * pi) * 20,
          top: top + cos(_controller.value * 2 * pi) * 20,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(115),
                  blurRadius: 90,
                  spreadRadius: 25,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [

        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xff050816),
                Color(0xff28195D),
                Color(0xffFF9FD6),
              ],
            ),
          ),
        ),

        glowingCircle(
          300,
          const Color(0xff33D6FF),
          -120,
          120,
        ),

        glowingCircle(
          250,
          const Color(0xffFF9FD6),
          900,
          100,
        ),

        glowingCircle(
          180,
          const Color(0xff7B61FF),
          250,
          600,
        ),

      ],
    );
  }
}