import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class LifestyleAiScreen extends StatelessWidget {
  const LifestyleAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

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
          'Lifestyle, Health & Career Hub',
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
                'Lifestyle AI & Health Coaching Hub',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Smart daily planners, habit trackers, travel itineraries, workout plans, medicine logs, and career coaches.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isMobile ? 2.0 : 1.3,
                ),
                children: [
                  _buildToolCard(
                    icon: Icons.today_rounded,
                    title: 'Daily Focus & Planner',
                    desc: 'Auto-prioritize tasks with Nova',
                    color: AppColors.cyberCyan,
                  ),
                  _buildToolCard(
                    icon: Icons.medical_services_rounded,
                    title: 'Medicine & Pill Tracker',
                    desc: 'Timely reminders for dosages & refills',
                    color: AppColors.emeraldGreen,
                  ),
                  _buildToolCard(
                    icon: Icons.flight_takeoff_rounded,
                    title: 'Travel & Itinerary Planner',
                    desc: 'Custom trip itineraries & budget tracker',
                    color: AppColors.neonPurple,
                  ),
                  _buildToolCard(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Finance & Tax Advisor',
                    desc: 'Expense tracking & educational tax tips',
                    color: AppColors.stellarAmber,
                  ),
                  _buildToolCard(
                    icon: Icons.restaurant_rounded,
                    title: 'Meal & Water Reminder',
                    desc: 'Stay hydrated and eat balanced meals',
                    color: AppColors.softPink,
                  ),
                  _buildToolCard(
                    icon: Icons.work_outline_rounded,
                    title: 'Career & Interview Coach',
                    desc: 'Simulate tech and executive interviews',
                    color: AppColors.novaBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withAlpha(100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
