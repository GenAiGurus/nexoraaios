import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../glass_card.dart';
import '../mascots/nova_bot_widget.dart';
import '../mascots/pinky_bot_widget.dart';

class RightActivityPanelWidget extends StatelessWidget {
  const RightActivityPanelWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      decoration: const BoxDecoration(
        color: AppColors.spaceNavBg,
        border: Border(
          left: BorderSide(color: AppColors.glassBorder, width: 1.2),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              const Icon(Icons.bolt, color: AppColors.cyberCyan, size: 20),
              const SizedBox(width: 8),
              const Text(
                'AI OS Pulse',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.emeraldGreen,
                  boxShadow: [
                    BoxShadow(color: AppColors.emeraldGreen, blurRadius: 6),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Mascots Active Status Widget
          GlassCard(
            padding: const EdgeInsets.all(14),
            borderColor: AppColors.glassBorderPurple,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Companions Status',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: const [
                        NovaBotWidget(size: 65),
                        SizedBox(height: 4),
                        Text('Nova', style: TextStyle(color: AppColors.cyberCyan, fontSize: 11, fontWeight: FontWeight.bold)),
                        Text('Logical Mode', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                      ],
                    ),
                    Column(
                      children: const [
                        PinkyBotWidget(size: 65),
                        SizedBox(height: 4),
                        Text('Pinky', style: TextStyle(color: AppColors.softPink, fontSize: 11, fontWeight: FontWeight.bold)),
                        Text('Creative Mode', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Today's Focus Progress Card
          GlassCard(
            padding: const EdgeInsets.all(14),
            borderColor: AppColors.glassBorderCyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Today\'s Goal Focus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '75%',
                      style: TextStyle(
                        color: AppColors.cyberCyan,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 6,
                    backgroundColor: AppColors.glassWhite15,
                    color: AppColors.cyberCyan,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '• Flutter AI Architecture completed\n• 3 Documents summarized\n• 1 Meeting scheduled',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Upcoming Meetings Stream
          const Text(
            'Upcoming Schedule',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: [
                _buildScheduleItem(
                  time: '11:00 AM',
                  title: 'AI Product Strategy Sync',
                  tag: 'Zoom',
                  color: AppColors.cyberCyan,
                ),
                _buildScheduleItem(
                  time: '02:30 PM',
                  title: 'Code Review with Nova',
                  tag: 'IDE',
                  color: AppColors.neonPurple,
                ),
                _buildScheduleItem(
                  time: '05:00 PM',
                  title: 'Creative Sprint with Pinky',
                  tag: 'Design',
                  color: AppColors.softPink,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem({
    required String time,
    required String title,
    required String tag,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.glassWhite05,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(40),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
