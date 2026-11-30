import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../glass_container.dart';

/// Phase 4 - Web & Desktop Left Collapsible Sidebar (Integrated NavSection Riverpod Provider)
class DesktopSidebar extends ConsumerStatefulWidget {
  const DesktopSidebar({super.key});

  @override
  ConsumerState<DesktopSidebar> createState() => _DesktopSidebarState();
}

class _DesktopSidebarState extends ConsumerState<DesktopSidebar> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final activeLifeMode = ref.watch(lifeModeProvider);
    final activeSection = ref.watch(activeNavSectionProvider);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: _isCollapsed ? 80 : 250,
      margin: const EdgeInsets.all(12),
      child: GlassContainer(
        borderRadius: 24,
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.glassBorderCyan,
        child: Column(
          children: [
            // Header: Logo + Title + Collapse Toggle
            Row(
              children: [
                Image.asset(
                  'assets/logo/nexora_logo.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cyberCyan,
                    ),
                    child: const Icon(Icons.bolt, color: Colors.white, size: 20),
                  ),
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NEXORA',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'AI Life OS',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                IconButton(
                  icon: Icon(
                    _isCollapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _isCollapsed = !_isCollapsed),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search Bar Input
            if (!_isCollapsed) ...[
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(70),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withAlpha(20)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        style: TextStyle(color: Colors.white, fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'Quick search (⌘K)...',
                          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Active Life Mode Pill Badge
            if (!_isCollapsed) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.cyberCyan.withAlpha(35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cyberCyan.withAlpha(100)),
                ),
                child: Row(
                  children: [
                    Icon(activeLifeMode.icon, size: 16, color: AppColors.cyberCyan),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activeLifeMode.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 8),

            // Main Navigation Links List
            Expanded(
              child: ListView(
                children: [
                  _buildNavItem(NavSection.home, activeSection),
                  _buildNavItem(NavSection.aiChat, activeSection),
                  _buildNavItem(NavSection.calendar, activeSection),
                  _buildNavItem(NavSection.workspace, activeSection),
                  _buildNavItem(NavSection.notes, activeSection),
                  _buildNavItem(NavSection.health, activeSection),
                  _buildNavItem(NavSection.finance, activeSection),
                  _buildNavItem(NavSection.government, activeSection),
                  _buildNavItem(NavSection.learning, activeSection),
                  _buildNavItem(NavSection.travel, activeSection),
                  _buildNavItem(NavSection.voiceAssistant, activeSection),
                  _buildNavItem(NavSection.documents, activeSection),
                  _buildNavItem(NavSection.imageGenerator, activeSection),
                  _buildNavItem(NavSection.familyHub, activeSection),
                  _buildNavItem(NavSection.kidsZone, activeSection),
                  _buildNavItem(NavSection.seniorCare, activeSection),
                  _buildNavItem(NavSection.profile, activeSection),
                  _buildNavItem(NavSection.adminDashboard, activeSection),
                ],
              ),
            ),

            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 8),

            // Settings & Profile Footer
            _buildNavItem(NavSection.settings, activeSection),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(NavSection section, NavSection activeSection) {
    final isSelected = activeSection == section;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.cyberCyan.withAlpha(35) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: AppColors.cyberCyan.withAlpha(120)) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ref.read(activeNavSectionProvider.notifier).state = section;
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Icon(
                  section.icon,
                  color: isSelected ? AppColors.cyberCyan : AppColors.textSecondary,
                  size: 18,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.title,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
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
