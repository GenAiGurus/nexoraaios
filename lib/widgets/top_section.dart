import 'package:flutter/material.dart';

class TopSection extends StatelessWidget {
  const TopSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return SizedBox(
      height: 340,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [

          // Logo Glow
          Positioned(
            top: 10,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyanAccent.withValues(alpha: 0.30),
                    blurRadius: 80,
                    spreadRadius: 8,
                  ),
                  BoxShadow(
                    color: Colors.purpleAccent.withValues(alpha: 0.25),
                    blurRadius: 90,
                    spreadRadius: 15,
                  ),
                ],
              ),
            ),
          ),

          // Logo
          Positioned(
            top: 0,
            child: Image.asset(
              "assets/logo/nexora_logo.png",
              width: width * .52,
            ),
          ),

          // Left Bot
          Positioned(
            left: 5,
            top: 130,
            child: Image.asset(
              "assets/bots/blue_bot.png",
              width: width * .34,
            ),
          ),

          // Right Bot
          Positioned(
            right: 5,
            top: 130,
            child: Image.asset(
              "assets/bots/pink_bot.png",
              width: width * .34,
            ),
          ),

          // Left Speech Bubble
          Positioned(
            left: 0,
            top: 95,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xff163A8A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                "Let's achieve\nour dreams\n together! 💙",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),

          // Right Speech Bubble
          Positioned(
            right: 0,
            top: 95,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xffFF4FA3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                "Let's grow\nwith AI! 💖",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
                    // NEXORA Title
          const Positioned(
            bottom: 42,
            child: Text(
              "NEXORA",
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    color: Color(0xff29B6F6),
                    blurRadius: 20,
                  ),
                  Shadow(
                    color: Color(0xffE91E63),
                    blurRadius: 35,
                  ),
                ],
              ),
            ),
          ),

          // Subtitle
          const Positioned(
            bottom: 18,
            child: Text(
              "Your AI Companion for Life",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
              ),
            ),
          ),

        ],
      ),
    );
  }
}