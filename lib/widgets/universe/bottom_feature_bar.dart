import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class BottomFeatureBarWidget extends StatelessWidget {
  const BottomFeatureBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 520),
      margin: const EdgeInsets.only(top: 24, bottom: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.glassWhite10,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.glassBorderWhite, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(100),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFeaturePillar(
                  icon: Icons.shield_outlined,
                  title: 'Secure & Private',
                  desc: 'Your data is always safe with us.',
                  color: AppColors.cyberCyan,
                ),
                _buildFeaturePillar(
                  icon: Icons.psychology_outlined,
                  title: 'AI Powered',
                  desc: 'Smart guidance, tailored for you.',
                  color: AppColors.neonPurple,
                ),
                _buildFeaturePillar(
                  icon: Icons.track_changes_outlined,
                  title: 'Goal Oriented',
                  desc: 'Plan, track & achieve your goals.',
                  color: AppColors.softPink,
                ),
                _buildFeaturePillar(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Personalized',
                  desc: 'Made just for you, every step.',
                  color: AppColors.stellarAmber,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturePillar({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              shape: BoxShape.circle,
              border: Border.all(color: color.withAlpha(100), width: 1),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
