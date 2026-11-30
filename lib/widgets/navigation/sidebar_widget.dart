import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../nexora_logo.dart';

class LeftSidebarWidget extends ConsumerWidget {
  const LeftSidebarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSection = ref.watch(activeNavSectionProvider);

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.spaceNavBg,
        border: Border(
          right: BorderSide(color: AppColors.glassBorder, width: 1.2),
        ),
      ),
      child: Column(
        children: [
          // Top Brand Header with Nexora Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Row(
              children: [
                const NexoraLogoWidget(size: 38, showGlow: true),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXORA',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [AppColors.cyberCyan, AppColors.softPink],
                          ).createShader(const Rect.fromLTWH(0, 0, 150, 20)),
                      ),
                    ),
                    const Text(
                      'AI Operating System',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.glassBorder),

          // Main Nav Links List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              children: [
                _buildSectionHeader('CORE DASHBOARD'),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.dashboard_rounded,
                  label: 'Home OS',
                  section: NavSection.home,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.forum_rounded,
                  label: 'AI Companion',
                  section: NavSection.aiChat,
                  activeSection: activeSection,
                  badge: 'Nova & Lumi',
                ),

                const SizedBox(height: 16),
                _buildSectionHeader('AI SUITE'),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.mic_rounded,
                  label: 'Voice Assistant',
                  section: NavSection.voiceAssistant,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.description_rounded,
                  label: 'Document AI & OCR',
                  section: NavSection.documentAi,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.palette_rounded,
                  label: 'Image Generator',
                  section: NavSection.imageGen,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.slideshow_rounded,
                  label: 'Slides & Resume',
                  section: NavSection.presentationResume,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.code_rounded,
                  label: 'Code Studio',
                  section: NavSection.codeStudio,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.auto_stories_rounded,
                  label: 'Study & Flashcards',
                  section: NavSection.studyProductivity,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.psychology_rounded,
                  label: 'Lifestyle & Coach',
                  section: NavSection.lifestyleAi,
                  activeSection: activeSection,
                ),

                const SizedBox(height: 16),
                _buildSectionHeader('WORKSPACE'),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.view_kanban_rounded,
                  label: 'Workspace Kanban',
                  section: NavSection.workspace,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.note_alt_rounded,
                  label: 'Notes',
                  section: NavSection.notes,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.folder_open_rounded,
                  label: 'Documents',
                  section: NavSection.documents,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.calendar_month_rounded,
                  label: 'Calendar',
                  section: NavSection.calendar,
                  activeSection: activeSection,
                ),

                const SizedBox(height: 16),
                _buildSectionHeader('SYSTEM'),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.person_rounded,
                  label: 'Profile & Badges',
                  section: NavSection.profile,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  section: NavSection.settings,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.admin_panel_settings_rounded,
                  label: 'Admin Dashboard',
                  section: NavSection.adminDashboard,
                  activeSection: activeSection,
                  badge: 'Admin',
                ),
              ],
            ),
          ),

          // User Footer Quick Profile Card
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.glassWhite05,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.cyberCyan,
                  child: Text('A', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alex Vance',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Pro AI Operator',
                        style: TextStyle(color: AppColors.cyberCyan, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: AppColors.textMuted, size: 18),
                  onPressed: () {
                    ref.read(activeNavSectionProvider.notifier).state = NavSection.home;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 6, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required WidgetRef ref,
    required IconData icon,
    required String label,
    required NavSection section,
    required NavSection activeSection,
    String? badge,
  }) {
    final isSelected = section == activeSection;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            ref.read(activeNavSectionProvider.notifier).state = section;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isSelected ? AppColors.cyberCyan.withAlpha(25) : Colors.transparent,
              border: Border.all(
                color: isSelected ? AppColors.cyberCyan.withAlpha(120) : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? AppColors.cyberCyan : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.cyberCyan : AppColors.glassWhite15,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
