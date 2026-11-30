import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_container.dart';
import '../providers/navigation_provider.dart';
import '../widgets/universe/living_universe_background.dart';
import '../widgets/universe/mascot_sitting_pair.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = AuthService.currentUser;
    final displayName = user?.displayName ?? user?.email?.split('@').first ?? 'Commander';
    final notesAsync = ref.watch(notesStreamProvider);
    final tasksAsync = ref.watch(tasksStreamProvider);
    final calendarAsync = ref.watch(calendarStreamProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;

    // Helper to render empty state when data is missing
    Widget emptyState(String message) => GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          borderColor: AppColors.glassBorderCyan.withAlpha(80),
          child: Center(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        );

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
          'Executive Dashboard',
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
              // Hero Greeting & Mascot Banner
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back, $displayName 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your NEXORA ecosystem is operating at peak efficiency. All AI modules active.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const MascotSittingPairWidget(botSize: 110),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Dynamic Metrics Row
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Active Notes',
                      count: notesAsync.value?.length.toString() ?? '0',
                      icon: Icons.note_alt_rounded,
                      color: AppColors.cyberCyan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Pending Tasks',
                      count: tasksAsync.value?.length.toString() ?? '0',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.softPink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Events',
                      count: calendarAsync.value?.length.toString() ?? '0',
                      icon: Icons.calendar_month_rounded,
                      color: AppColors.stellarAmber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Modules Quick Jump Grid
              const Text(
                'Ecosystem Core Modules',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 2 : 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isMobile ? 1.4 : 1.5,
                ),
                children: [
                  _buildModuleTile(
                    context,
                    title: 'Tasks & Boards',
                    icon: Icons.task_alt_rounded,
                    color: AppColors.cyberCyan,
                    route: AppRoutes.tasks,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'Projects',
                    icon: Icons.account_tree_rounded,
                    color: AppColors.softPink,
                    route: AppRoutes.projects,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'Resume Builder',
                    icon: Icons.description_rounded,
                    color: AppColors.emeraldGreen,
                    route: AppRoutes.resumeBuilder,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'Presentation AI',
                    icon: Icons.slideshow_rounded,
                    color: AppColors.stellarAmber,
                    route: AppRoutes.presentationBuilder,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'OCR Scanner',
                    icon: Icons.document_scanner_rounded,
                    color: AppColors.neonPurple,
                    route: AppRoutes.ocr,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'PDF Intelligence',
                    icon: Icons.picture_as_pdf_rounded,
                    color: Colors.redAccent,
                    route: AppRoutes.pdfAi,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'Deep Research AI',
                    icon: Icons.manage_search_rounded,
                    color: Colors.blueAccent,
                    route: AppRoutes.researchAi,
                  ),
                  _buildModuleTile(
                    context,
                    title: 'Translation AI',
                    icon: Icons.translate_rounded,
                    color: Colors.tealAccent,
                    route: AppRoutes.translation,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Premium Sections – Health, Medicine, Finance, Learning, Government
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                children: [
                  // Health Summary (placeholder empty state)
                  notesAsync.when(
                    data: (data) => data.isEmpty
                        ? emptyState('No health data available')
                        : emptyState('Health data not available'),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, _) => emptyState('Failed to load health data'),
                  ),
                  // Medicine Reminder (placeholder)
                  emptyState('No medicine reminders set'),
                  // Finance Summary (placeholder)
                  emptyState('Finance data not available'),
                  // Learning Progress (placeholder)
                  emptyState('Learning progress not tracked yet'),
                  // Government Alerts (placeholder)
                  emptyState('No government alerts'),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions Grid (already defined earlier, kept for consistency)
              const Text(
                'Quick Actions',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildQuickActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'AI Chat',
                    color: AppColors.cyberCyan,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.aiChat,
                  ),
                  _buildQuickActionButton(
                    icon: Icons.mic_none_rounded,
                    label: 'Voice Assistant',
                    color: AppColors.softPink,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.voiceAssistant,
                  ),
                  _buildQuickActionButton(
                    icon: Icons.medical_services_outlined,
                    label: 'Medicine & Health',
                    color: AppColors.emeraldGreen,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.health,
                  ),
                  _buildQuickActionButton(
                    icon: Icons.account_balance_outlined,
                    label: 'Government Docs',
                    color: AppColors.stellarAmber,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.government,
                  ),
                  _buildQuickActionButton(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Finance & Tax',
                    color: AppColors.neonPurple,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.finance,
                  ),
                  _buildQuickActionButton(
                    icon: Icons.school_outlined,
                    label: 'Learning Hub',
                    color: Colors.blueAccent,
                    onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.learning,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Previews Section Grid (Recent Chats, Calendar, Notes, Documents)
              const Text(
                'Ecosystem Previews',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 700;
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildPreviewCard(
                              title: 'Recent Chats',
                              icon: Icons.chat_rounded,
                              color: AppColors.cyberCyan,
                              items: ['Discussion on project architecture', 'Recipe suggestion for dinner'],
                              onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.aiChat,
                            ),
                          ),
                          if (!isNarrow) const SizedBox(width: 16),
                          if (!isNarrow)
                            Expanded(
                              child: _buildPreviewCard(
                                title: 'Calendar Preview',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.softPink,
                                items: ['10:30 AM - Team Sync', '04:00 PM - Medication Reminder'],
                                onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.calendar,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPreviewCard(
                              title: 'Notes Preview',
                              icon: Icons.note_alt_rounded,
                              color: AppColors.stellarAmber,
                              items: ['NEXORA roadmap ideas', 'Shopping list for week'],
                              onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.notes,
                            ),
                          ),
                          if (!isNarrow) const SizedBox(width: 16),
                          if (!isNarrow)
                            Expanded(
                              child: _buildPreviewCard(
                                title: 'Documents Preview',
                                icon: Icons.description_rounded,
                                color: AppColors.neonPurple,
                                items: ['Prescription_Scan.pdf', 'Tax_Summary_2026.pdf'],
                                onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.documents,
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withAlpha(100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            count,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderColor: color.withAlpha(80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
    required VoidCallback onTap,
  }) {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      borderColor: Colors.white.withAlpha(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 12),
                onPressed: onTap,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text('No items', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(width: 4, height: 4, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
