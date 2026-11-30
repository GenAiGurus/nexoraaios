import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class LearningHubScreen extends StatelessWidget {
  const LearningHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    final courses = [
      {'title': 'Flutter & Dart Mastery', 'icon': Icons.flutter_dash_rounded, 'color': AppColors.cyberCyan, 'desc': 'Cross-platform app development & architecture'},
      {'title': 'Python & AI Engineering', 'icon': Icons.code_rounded, 'color': AppColors.stellarAmber, 'desc': 'Machine learning, PyTorch & LLM fine-tuning'},
      {'title': 'Java & Enterprise Backend', 'icon': Icons.coffee_rounded, 'color': AppColors.softPink, 'desc': 'Spring Boot microservices & multithreading'},
      {'title': 'C++ System Programming', 'icon': Icons.terminal_rounded, 'color': AppColors.neonPurple, 'desc': 'Low-level memory management & DSA algorithms'},
      {'title': 'Cloud & DevOps (AWS/GCP)', 'icon': Icons.cloud_rounded, 'color': Colors.blueAccent, 'desc': 'Docker, Kubernetes, CI/CD & Terraform'},
      {'title': 'Cyber Security & Hacking', 'icon': Icons.security_rounded, 'color': Colors.redAccent, 'desc': 'Penetration testing & network security'},
      {'title': 'DSA & LeetCode Practice', 'icon': Icons.account_tree_rounded, 'color': AppColors.emeraldGreen, 'desc': 'Trees, Graphs, Dynamic Programming & Big O'},
      {'title': 'Tech Interview Preparation', 'icon': Icons.business_center_rounded, 'color': Colors.tealAccent, 'desc': 'System design, behavioral & mock interviews'},
    ];

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Learning Hub & Academy', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('NEXORA AI Academy', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Master Programming, AI, Cloud, DSA, and Interview Preparation with Nova AI.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 3,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isMobile ? 2.2 : 1.5,
                ),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final c = courses[index];
                  final color = c['color'] as Color;
                  return GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: color.withAlpha(100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(c['icon'] as IconData, color: color, size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                c['title'] as String,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c['desc'] as String,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Free Interactive', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 14),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
