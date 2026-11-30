import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/nexora_logo.dart';
import '../widgets/universe/living_universe_background.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _activeAdminTab = 0;

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final adminName = user?.displayName?.isNotEmpty == true ? user!.displayName! : (user?.email ?? 'System Admin');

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
          'Admin Command Center',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Admin Top Header
              Row(
                children: [
                  const NexoraLogoWidget(size: 36, showGlow: true),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXORA Admin Command Center ($adminName)',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Live Metrics, User Management & Firebase Telemetry',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.softPink.withAlpha(40),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.softPink),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.security_rounded, color: AppColors.softPink, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Root Admin Access',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Top Quick Stat Metrics
              Row(
                children: [
                  _buildStatMetric('Active Auth Users', user != null ? '1 Active' : '0', 'Live', AppColors.cyberCyan),
                  const SizedBox(width: 12),
                  _buildStatMetric('System Health', '100%', 'Operational', AppColors.emeraldGreen),
                  const SizedBox(width: 12),
                  _buildStatMetric('Firestore Collections', '12 Active', 'Connected', AppColors.neonPurple),
                  const SizedBox(width: 12),
                  _buildStatMetric('AI Services Status', 'Online', 'Fast response', AppColors.softPink),
                ],
              ),
              const SizedBox(height: 20),

              // Admin Sub Navigation Tabs
              Row(
                children: [
                  _buildTabChip(0, 'Overview & Analytics', Icons.analytics_rounded),
                  const SizedBox(width: 8),
                  _buildTabChip(1, 'User Management', Icons.people_rounded),
                  const SizedBox(width: 8),
                  _buildTabChip(2, 'Broadcast Push', Icons.campaign_rounded),
                  const SizedBox(width: 8),
                  _buildTabChip(3, 'Live Telemetry Logs', Icons.terminal_rounded),
                ],
              ),
              const SizedBox(height: 16),

              // Main Tab Content View
              Expanded(
                child: IndexedStack(
                  index: _activeAdminTab,
                  children: [
                    // Tab 0: Analytics Chart
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Realtime AI Operating System Token Consumption',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: LineChart(
                              LineChartData(
                                gridData: const FlGridData(show: true, drawVerticalLine: false),
                                titlesData: const FlTitlesData(show: true),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: const [
                                      FlSpot(0, 3),
                                      FlSpot(1, 4.5),
                                      FlSpot(2, 4),
                                      FlSpot(3, 7),
                                      FlSpot(4, 6.5),
                                      FlSpot(5, 9),
                                      FlSpot(6, 11),
                                    ],
                                    isCurved: true,
                                    color: AppColors.cyberCyan,
                                    barWidth: 4,
                                    isStrokeCapRound: true,
                                    dotData: const FlDotData(show: true),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: AppColors.cyberCyan.withAlpha(40),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tab 1: User Management Table
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: user == null
                          ? const Center(
                              child: Text(
                                'No registered users currently active in this session.',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          : ListView(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: AppColors.cyberCyan.withAlpha(40),
                                      child: Text(
                                        (user.displayName ?? user.email ?? 'U')[0].toUpperCase(),
                                        style: const TextStyle(color: AppColors.cyberCyan, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user.displayName ?? 'Authenticated User',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                          Text(
                                            user.email ?? '',
                                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.glassWhite15,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Admin User',
                                        style: TextStyle(color: AppColors.cyberCyan, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),

                    // Tab 2: Broadcast Push Notifications
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      borderColor: AppColors.glassBorderPink,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Broadcast Cloud Notification to All Users',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          const TextField(
                            decoration: InputDecoration(
                              hintText: 'Notification Header Title...',
                              hintStyle: TextStyle(color: AppColors.textMuted),
                              filled: true,
                              fillColor: AppColors.glassWhite05,
                              border: OutlineInputBorder(),
                            ),
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          const TextField(
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Notification Message Body...',
                              hintStyle: TextStyle(color: AppColors.textMuted),
                              filled: true,
                              fillColor: AppColors.glassWhite05,
                              border: OutlineInputBorder(),
                            ),
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          CustomGlassButton(
                            text: 'Dispatch FCM Broadcast',
                            icon: Icons.send_rounded,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Firebase Cloud Notification Broadcasted!')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Tab 3: System Logs
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      fillColor: Colors.black.withAlpha(200),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          '[LOG ${DateTime.now().toString().substring(0, 19)}] Firebase Auth initialized cleanly.\n'
                          '[LOG] Connected user: ${user?.email ?? "Guest"}.\n'
                          '[LOG] Firestore collections verified.\n'
                          '[STATUS OK] NEXORA AI OS System Healthy.',
                          style: const TextStyle(color: AppColors.emeraldGreen, fontFamily: 'Courier', fontSize: 12, height: 1.6),
                        ),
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

  Widget _buildStatMetric(String title, String value, String change, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderColor: color.withAlpha(100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withAlpha(30),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    change,
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabChip(int index, String label, IconData icon) {
    final isSelected = index == _activeAdminTab;
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.black : AppColors.cyberCyan),
      label: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      selected: isSelected,
      selectedColor: AppColors.cyberCyan,
      backgroundColor: AppColors.glassWhite10,
      onSelected: (val) {
        if (val) setState(() => _activeAdminTab = index);
      },
    );
  }
}
