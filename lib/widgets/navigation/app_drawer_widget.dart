import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../nexora_logo.dart';

class AppDrawerWidget extends ConsumerWidget {
  const AppDrawerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSection = ref.watch(activeNavSectionProvider);

    return Drawer(
      backgroundColor: AppColors.spaceNavBg,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const NexoraLogoWidget(size: 36, showGlow: true),
                  const SizedBox(width: 12),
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
                ],
              ),
            ),
            const Divider(color: AppColors.glassBorder),
            Expanded(
              child: ListView(
                children: [
                  _buildDrawerTile(ref, context, 'Home OS', Icons.dashboard_rounded, NavSection.home, activeSection),
                  _buildDrawerTile(ref, context, 'AI Companion', Icons.forum_rounded, NavSection.aiChat, activeSection),
                  _buildDrawerTile(ref, context, 'Voice Assistant', Icons.mic_rounded, NavSection.voiceAssistant, activeSection),
                  _buildDrawerTile(ref, context, 'Document AI & OCR', Icons.description_rounded, NavSection.documentAi, activeSection),
                  _buildDrawerTile(ref, context, 'Image Generator', Icons.palette_rounded, NavSection.imageGen, activeSection),
                  _buildDrawerTile(ref, context, 'Slides & Resume', Icons.slideshow_rounded, NavSection.presentationResume, activeSection),
                  _buildDrawerTile(ref, context, 'Code Studio', Icons.code_rounded, NavSection.codeStudio, activeSection),
                  _buildDrawerTile(ref, context, 'Study & Flashcards', Icons.auto_stories_rounded, NavSection.studyProductivity, activeSection),
                  _buildDrawerTile(ref, context, 'Lifestyle Assistant', Icons.psychology_rounded, NavSection.lifestyleAi, activeSection),
                  _buildDrawerTile(ref, context, 'Workspace Kanban', Icons.view_kanban_rounded, NavSection.workspace, activeSection),
                  _buildDrawerTile(ref, context, 'Notes', Icons.note_alt_rounded, NavSection.notes, activeSection),
                  _buildDrawerTile(ref, context, 'Documents', Icons.folder_open_rounded, NavSection.documents, activeSection),
                  _buildDrawerTile(ref, context, 'Calendar', Icons.calendar_month_rounded, NavSection.calendar, activeSection),
                  _buildDrawerTile(ref, context, 'Profile & Stats', Icons.person_rounded, NavSection.profile, activeSection),
                  _buildDrawerTile(ref, context, 'Settings', Icons.settings_rounded, NavSection.settings, activeSection),
                  _buildDrawerTile(ref, context, 'Admin Dashboard', Icons.admin_panel_settings_rounded, NavSection.adminDashboard, activeSection),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerTile(WidgetRef ref, BuildContext context, String label, IconData icon, NavSection section, NavSection activeSection) {
    final isSelected = section == activeSection;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.cyberCyan : AppColors.textSecondary),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {
        ref.read(activeNavSectionProvider.notifier).state = section;
        Navigator.pop(context);
      },
    );
  }
}
