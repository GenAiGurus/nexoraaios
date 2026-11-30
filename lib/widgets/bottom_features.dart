import 'package:flutter/material.dart';

class BottomFeatures extends StatelessWidget {
  const BottomFeatures({super.key});

  @override
  Widget build(BuildContext context) {

    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [

          _Feature(
            icon: Icons.lock_outline,
            title: "Secure",
            color: Color(0xff33D6FF),
          ),

          _Feature(
            icon: Icons.psychology_alt_outlined,
            title: "AI Powered",
            color: Color(0xff7B61FF),
          ),

          _Feature(
            icon: Icons.track_changes,
            title: "Goal\nOriented",
            color: Color(0xffFF9FD6),
          ),

          _Feature(
            icon: Icons.auto_awesome,
            title: "Personalized",
            color: Color(0xffB084FF),
          ),

        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _Feature({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 90,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withAlpha(30),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(46),
              blurRadius: 22,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}