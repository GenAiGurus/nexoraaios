import 'package:flutter/material.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _voiceFeedback = true;
  bool _privacyMode = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'System Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'System Settings & Preferences',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Customize theme aesthetics, privacy safeguards & AI companion behaviors.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      icon: Icons.notifications_active_rounded,
                      title: 'Push Notifications',
                      subtitle: 'Receive instant alerts from Nova & Pinky',
                      value: _pushNotifications,
                      onChanged: (val) => setState(() => _pushNotifications = val),
                    ),
                    const Divider(color: AppColors.glassBorder),
                    _buildSwitchTile(
                      icon: Icons.graphic_eq_rounded,
                      title: 'Voice Audio Feedback',
                      subtitle: 'Spoken responses for voice assistant commands',
                      value: _voiceFeedback,
                      onChanged: (val) => setState(() => _voiceFeedback = val),
                    ),
                    const Divider(color: AppColors.glassBorder),
                    _buildSwitchTile(
                      icon: Icons.security_rounded,
                      title: 'Zero Data Storage Privacy Mode',
                      subtitle: 'Prevent AI training on your private documents & chats',
                      value: _privacyMode,
                      onChanged: (val) => setState(() => _privacyMode = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.cyberCyan),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About NEXORA AI OS v1.0.0',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Created by World-Class AI Engineers & HCI Designers',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('NEXORA AI OS is up to date (v1.0.0).')),
                        );
                      },
                      child: const Text('Check Updates', style: TextStyle(color: AppColors.cyberCyan)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withAlpha(40),
                  foregroundColor: Colors.redAccent,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout Account', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () async {
                  await AuthService.signOut();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.cyberCyan, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.cyberCyan.withAlpha(150),
          activeThumbColor: AppColors.cyberCyan,
        ),
      ],
    );
  }
}
