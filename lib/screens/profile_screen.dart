import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = AuthService.currentUser;
    final userProfileAsync = ref.watch(userProfileProvider);
    final userProfile = userProfileAsync.value;

    final displayName = userProfile?.displayName.isNotEmpty == true
        ? userProfile!.displayName
        : (authUser?.displayName?.isNotEmpty == true
            ? authUser!.displayName!
            : (authUser?.email?.split('@').first ?? 'Commander'));

    final email = userProfile?.email.isNotEmpty == true
        ? userProfile!.email
        : (authUser?.email ?? 'No email provided');

    final initials = displayName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase();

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
          'User Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
              }
            },
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Card Header
              GlassCard(
                padding: const EdgeInsets.all(24),
                borderColor: AppColors.glassBorderCyan,
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppColors.cyberCyan, AppColors.neonPurple],
                            ),
                            boxShadow: AppColors.cyanGlow,
                          ),
                          child: Center(
                            child: Text(
                              initials.isEmpty ? 'NX' : initials,
                              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.emeraldGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, color: Colors.black, size: 14),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.workspace_premium_rounded, color: AppColors.stellarAmber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'NEXORA ${userProfile?.lifeMode ?? 'Professional'} Plan',
                                style: const TextStyle(color: AppColors.stellarAmber, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Achievement Badges
              const Text(
                'Earned Achievement Badges',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildBadge('⚡ Prompt Master', '1,000+ AI Queries', AppColors.cyberCyan),
                  const SizedBox(width: 12),
                  _buildBadge('🎨 Creative Prodigy', '50+ Decks Built', AppColors.softPink),
                  const SizedBox(width: 12),
                  _buildBadge('🛡️ Security Sentinel', 'Zero Data Leaks', AppColors.emeraldGreen),
                ],
              ),

              const SizedBox(height: 24),
              const Text(
                'Weekly AI Companion Usage Analytics',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // FLChart Bar Chart for AI Usage Stats
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                              if (value.toInt() < days.length) {
                                return Text(
                                  days[value.toInt()],
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        _makeBar(0, 45, 60),
                        _makeBar(1, 70, 85),
                        _makeBar(2, 50, 40),
                        _makeBar(3, 90, 75),
                        _makeBar(4, 65, 80),
                        _makeBar(5, 30, 50),
                        _makeBar(6, 80, 95),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons Row (Logout & Profile Edit)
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
                label: const Text('End Session / Logout', style: TextStyle(fontWeight: FontWeight.bold)),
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

  static BarChartGroupData _makeBar(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: y1, color: AppColors.cyberCyan, width: 8),
        BarChartRodData(toY: y2, color: AppColors.softPink, width: 8),
      ],
    );
  }

  Widget _buildBadge(String title, String desc, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderColor: color.withAlpha(100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              desc,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
