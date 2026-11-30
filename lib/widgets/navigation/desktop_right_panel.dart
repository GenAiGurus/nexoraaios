import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../glass_container.dart';

/// Phase 4 - Web & Desktop Right AI Activity Panel
class DesktopRightPanel extends StatelessWidget {
  const DesktopRightPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.all(12),
      child: GlassContainer(
        borderRadius: 24,
        padding: const EdgeInsets.all(18),
        borderColor: AppColors.glassBorderPink,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: AI Companion Status
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.emeraldGreen,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emeraldGreen,
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'AI Companion Active',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nova & Pinky Mascot Pair Display Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(60),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withAlpha(20)),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/bots/blue_bot.png',
                    width: 42,
                    height: 42,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.smart_toy_rounded,
                      color: AppColors.novaBlue,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/bots/pink_bot.png',
                    width: 42,
                    height: 42,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.pinkyPink,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Nova & Pinky',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Standing by to assist',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Active Context Card
            const Text(
              'Active Context',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softPink.withAlpha(20),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.softPink.withAlpha(60)),
              ),
              child: const Text(
                'Analyzing daily focus, prescription reminders, and workspace tasks.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Prompt Actions Section
            const Text(
              'Quick AI Actions',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildPromptPill('📝 Summarize Notes'),
                _buildPromptPill('📧 Compose Email'),
                _buildPromptPill('💊 Log Medication'),
                _buildPromptPill('📅 Plan My Day'),
                _buildPromptPill('📊 Tax Advice'),
              ],
            ),

            const Spacer(),

            // Audio Waveform Visualizer Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(80),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cyberCyan.withAlpha(60)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.graphic_eq_rounded, color: AppColors.cyberCyan, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Voice Listening...',
                      style: TextStyle(
                        color: AppColors.cyberCyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.cyberCyan,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic, color: AppColors.spaceDarkBg, size: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(25)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
        ),
      ),
    );
  }
}
