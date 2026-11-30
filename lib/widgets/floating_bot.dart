import 'dart:math';
import 'package:flutter/material.dart';

class FloatingBot extends StatefulWidget {
  final String imagePath;
  final Alignment alignment;

  const FloatingBot({
    super.key,
    required this.imagePath,
    required this.alignment,
  });

  @override
  State<FloatingBot> createState() => _FloatingBotState();
}

class _FloatingBotState extends State<FloatingBot>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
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

      child: AnimatedBuilder(

        animation: controller,

        builder: (context, child) {

          final floating =
              sin(controller.value * 2 * pi) * 18;

          final breathing =
              1 + sin(controller.value * 2 * pi) * .03;

          final rotation =
              sin(controller.value * 2 * pi) * .03;

          return Transform.translate(

            offset: Offset(0, floating),

            child: Transform.rotate(

              angle: rotation,

              child: Transform.scale(

                scale: breathing,

                child: Container(

                  margin: const EdgeInsets.symmetric(horizontal: 40),

                  decoration: BoxDecoration(

                    boxShadow: [

                      BoxShadow(

                        color: widget.imagePath.contains("blue")
                            ? Colors.cyanAccent.withOpacity(.45)
                            : Colors.pinkAccent.withOpacity(.45),

                        blurRadius: 60,

                        spreadRadius: 10,

                      ),

                    ],

                  ),

                  child: Image.asset(

                    widget.imagePath,

                    height: 230,

                    fit: BoxFit.contain,

                  ),

                ),

              ),

            ),

          );

        },

      ),

    );

  }

}