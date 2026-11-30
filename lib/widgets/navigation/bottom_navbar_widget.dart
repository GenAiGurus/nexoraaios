import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';

class BottomNavbarWidget extends ConsumerWidget {
  const BottomNavbarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSection = ref.watch(activeNavSectionProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.spaceNavBg.withAlpha(200),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.glassBorderCyan, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(140),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  ref: ref,
                  icon: Icons.dashboard_rounded,
                  label: 'Home',
                  section: NavSection.home,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.forum_rounded,
                  label: 'AI Chat',
                  section: NavSection.aiChat,
                  activeSection: activeSection,
                ),
                _buildNavItem(
                  ref: ref,
                  icon: Icons.view_kanban_rounded,
                  label: 'Workspace',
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
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  section: NavSection.profile,
                  activeSection: activeSection,
                ),
              ],
            ),
          ),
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
  }) {
    final isSelected = section == activeSection;

    return GestureDetector(
      onTap: () {
        ref.read(activeNavSectionProvider.notifier).state = section;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cyberCyan.withAlpha(35) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.cyberCyan : AppColors.textMuted,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
