import 'dart:math';
import 'package:flutter/material.dart';

class BotSparkles extends StatefulWidget {
  final Alignment alignment;

  const BotSparkles({
    super.key,
    required this.alignment,
  });

  @override
  State<BotSparkles> createState() => _BotSparklesState();
}

class _BotSparklesState extends State<BotSparkles>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Align(
      alignment: widget.alignment,
      child: SizedBox(
        width: 280,
        height: 280,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {

            return Stack(
              children: List.generate(18, (i) {

                final angle = i * 20.0;

                final radius =
                    90 + sin(controller.value * 2 * pi + i) * 18;

                final x =
                    140 + cos(angle * pi / 180) * radius;

                final y =
                    140 + sin(angle * pi / 180) * radius;

                return Positioned(
                  left: x,
                  top: y,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: i.isEven
                          ? const Color(0xff33D6FF)
                          : const Color(0xffB084FF),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: i.isEven
                              ? const Color(0xff33D6FF)
                              : const Color(0xffB084FF),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}