import 'dart:math';
import 'package:flutter/material.dart';

class NeuralNetworkBackground extends StatefulWidget {
  const NeuralNetworkBackground({super.key});

  @override
  State<NeuralNetworkBackground> createState() =>
      _NeuralNetworkBackgroundState();
}

class _NeuralNetworkBackgroundState
    extends State<NeuralNetworkBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  final List<_Node> nodes = [];

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    final random = Random();

    for (int i = 0; i < 40; i++) {
      nodes.add(
        _Node(
          random.nextDouble(),
          random.nextDouble(),
        ),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {

        return CustomPaint(
          size: Size.infinite,
          painter: _NeuralPainter(
            nodes,
            controller.value,
          ),
        );

      },
    );
  }
}

class _Node {

  double x;
  double y;

  _Node(this.x, this.y);

}

class _NeuralPainter extends CustomPainter {

  final List<_Node> nodes;
  final double animation;

  _NeuralPainter(
    this.nodes,
    this.animation,
  );

  @override
  void paint(Canvas canvas, Size size) {

    final nodePaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(.65);

    final linePaint = Paint()
      ..strokeWidth = 1.2
      ..color = Colors.white.withOpacity(.10);

    for (final node in nodes) {

      final dx = node.x * size.width;
      final dy = node.y * size.height;

      canvas.drawCircle(
        Offset(dx, dy),
        2 + sin(animation * pi * 2) * .8,
        nodePaint,
      );

    }

    for (int i = 0; i < nodes.length; i++) {

      for (int j = i + 1; j < nodes.length; j++) {

        final dx1 = nodes[i].x * size.width;
        final dy1 = nodes[i].y * size.height;

        final dx2 = nodes[j].x * size.width;
        final dy2 = nodes[j].y * size.height;

        final distance = sqrt(
          pow(dx2 - dx1, 2) +
              pow(dy2 - dy1, 2),
        );

        if (distance < 160) {

          canvas.drawLine(
            Offset(dx1, dy1),
            Offset(dx2, dy2),
            linePaint,
          );

        }

      }

    }

    final pulse = Paint()
      ..color = Colors.cyanAccent.withOpacity(.9);

    final index =
        (animation * nodes.length).floor() %
            nodes.length;

    final node = nodes[index];

    canvas.drawCircle(
      Offset(
        node.x * size.width,
        node.y * size.height,
      ),
      5,
      pulse,
    );

  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }

}