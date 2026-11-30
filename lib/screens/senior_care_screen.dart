import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/mascots/nova_bot_widget.dart';
import '../widgets/universe/living_universe_background.dart';

class SeniorCareScreen extends ConsumerWidget {
  const SeniorCareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLargeText = ref.watch(largeTextProvider);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 28),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Senior Companion Mode',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isLargeText ? 24 : 20),
        ),
      ),
      body: LivingUniverseBackground(
        starCount: 180,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large Text Toggle Card
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.stellarAmber,
                child: Row(
                  children: [
                    const Icon(Icons.text_fields_rounded, color: AppColors.stellarAmber, size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Large Text & Easy Contrast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isLargeText ? 18 : 16)),
                          const Text('Enlarge all text labels for maximum readability.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                    Switch(
                      value: isLargeText,
                      activeColor: AppColors.stellarAmber,
                      onChanged: (val) => ref.read(largeTextProvider.notifier).state = val,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Giant Red SOS Alert Trigger Button
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.redAccent,
                      content: Text('🚨 EMERGENCY SOS BROADCASTED TO FAMILY CONTACTS & 911 HELPLINE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withAlpha(220),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.redAccent.withAlpha(150), blurRadius: 30, spreadRadius: 4),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 48),
                      const SizedBox(height: 8),
                      Text(
                        'EMERGENCY SOS',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: isLargeText ? 26 : 22, letterSpacing: 2),
                      ),
                      const SizedBox(height: 4),
                      const Text('Tap to immediately alert family & doctor', style: TextStyle(color: Colors.white, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Voice Assistant Shortcut
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.cyberCyan,
                child: Row(
                  children: [
                    const NovaBotWidget(size: 110, customSpeech: "Press mic to speak! 🎙️"),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Voice First Shortcuts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isLargeText ? 18 : 15)),
                          const SizedBox(height: 4),
                          const Text('Speak commands naturally without typing.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
