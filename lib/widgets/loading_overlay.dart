import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class LoadingOverlay extends StatefulWidget {
  final bool loading;

  const LoadingOverlay({
    super.key,
    required this.loading,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    if (!widget.loading) {
      return const SizedBox();
    }

    return BackdropFilter(

      filter: ImageFilter.blur(
        sigmaX: 12,
        sigmaY: 12,
      ),

      child: Container(

        color: Colors.black.withOpacity(.45),

        child: Center(

          child: AnimatedBuilder(

            animation: controller,

            builder: (_, __) {

              final scale =
                  1 + sin(controller.value * 2 * pi) * .05;

              return Transform.scale(

                scale: scale,

                child: Column(

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    Container(

                      width: 170,

                      height: 170,

                      decoration: BoxDecoration(

                        shape: BoxShape.circle,

                        boxShadow: [

                          BoxShadow(
                            color: Colors.cyanAccent.withOpacity(.35),
                            blurRadius: 80,
                          ),

                          BoxShadow(
                            color: Colors.purpleAccent.withOpacity(.35),
                            blurRadius: 120,
                          ),

                        ],

                      ),

                      child: Image.asset(
                        "assets/logo/nexora_logo.png",
                      ),

                    ),

                    const SizedBox(height: 30),

                    const Text(

                      "Nexora is thinking...",

                      style: TextStyle(

                        color: Colors.white,

                        fontSize: 20,

                        fontWeight: FontWeight.w600,

                      ),

                    ),

                    const SizedBox(height: 20),

                    SizedBox(

                      width: 180,

                      child: LinearProgressIndicator(

                        minHeight: 4,

                        backgroundColor: Colors.white12,

                        color: Colors.cyanAccent,

                        borderRadius:
                            BorderRadius.circular(50),

                      ),

                    ),

                  ],

                ),

              );

            },

          ),

        ),

      ),

    );

  }

}