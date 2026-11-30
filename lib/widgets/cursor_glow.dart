import 'dart:math';
import 'package:flutter/material.dart';

class CursorGlow extends StatefulWidget {
  final Widget child;

  const CursorGlow({
    super.key,
    required this.child,
  });

  @override
  State<CursorGlow> createState() => _CursorGlowState();
}

class _CursorGlowState extends State<CursorGlow>
    with SingleTickerProviderStateMixin {
  Offset cursor = const Offset(600, 300);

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
    return MouseRegion(
      onHover: (event) {
        setState(() {
          cursor = event.localPosition;
        });
      },
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Stack(
            children: [
              widget.child,

              IgnorePointer(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: GlowPainter(
                    cursor,
                    controller.value,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class GlowPainter extends CustomPainter {
  final Offset cursor;
  final double animation;

  GlowPainter(
    this.cursor,
    this.animation,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final radius = 180 + sin(animation * pi * 2) * 25;

    final bluePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xff33D6FF).withAlpha(56),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: cursor,
          radius: radius,
        ),
      );

    canvas.drawCircle(
      cursor,
      radius,
      bluePaint,
    );

    final pinkCenter = Offset(
      cursor.dx + 40,
      cursor.dy + 30,
    );

    final pinkPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xffFF9FD6).withAlpha(35),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: pinkCenter,
          radius: radius * .8,
        ),
      );

    canvas.drawCircle(
      pinkCenter,
      radius * .8,
      pinkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant GlowPainter oldDelegate) {
    return oldDelegate.cursor != cursor ||
        oldDelegate.animation != animation;
  }
}