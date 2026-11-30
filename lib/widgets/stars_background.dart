import 'dart:math';
import 'package:flutter/material.dart';

class StarsBackground extends StatelessWidget {
  const StarsBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final random = Random();

    return Stack(
      children: List.generate(150, (index) {
        return Positioned(
          left: random.nextDouble() *
              MediaQuery.of(context).size.width,
          top: random.nextDouble() *
              MediaQuery.of(context).size.height,
          child: Container(
            width: random.nextDouble() * 3 + 1,
            height: random.nextDouble() * 3 + 1,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}