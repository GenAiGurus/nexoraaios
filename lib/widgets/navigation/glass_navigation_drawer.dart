import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import '../../providers/navigation_provider.dart';
import '../../routes/app_router.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';

/// Phase 4 - Mobile Glass Navigation Drawer (Hamburger Menu)
class GlassNavigationDrawer extends ConsumerWidget {
  const GlassNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeLifeMode = ref.watch(lifeModeProvider);
    final activeSection = ref.watch(activeNavSectionProvider);
    final user = AuthService.currentUser;
    final displayName = user?.displayName ?? 'User Companion';

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: MediaQuery.of(context).size.width * 0.82,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.spaceDarkBg.withAlpha(210),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              border: Border.all(
                color: AppColors.glassBorderCyan,
                width: 1.5,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Drawer Header with Logo & Active Life Mode Badge
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/logo/nexora_logo.png',
                              width: 44,
                              height: 44,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.cyberCyan,
                                ),
                                child: const Icon(Icons.bolt, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NEXORA',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 3.0,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'AI Life Companion OS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Active Life Mode Pill Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cyberCyan.withAlpha(35),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cyberCyan.withAlpha(120)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(activeLifeMode.icon, size: 16, color: AppColors.cyberCyan),
                              const SizedBox(width: 8),
                              Text(
                                activeLifeMode.displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(color: Colors.white12, height: 1),

                  // Menu Items List
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      children: [
                        _buildDrawerItem(context, ref, NavSection.home, activeSection),
                        _buildDrawerItem(context, ref, NavSection.aiChat, activeSection),
                        _buildDrawerItem(context, ref, NavSection.calendar, activeSection),
                        _buildDrawerItem(context, ref, NavSection.workspace, activeSection),
                        _buildDrawerItem(context, ref, NavSection.notes, activeSection),
                        _buildDrawerItem(context, ref, NavSection.health, activeSection),
                        _buildDrawerItem(context, ref, NavSection.finance, activeSection),
                        _buildDrawerItem(context, ref, NavSection.government, activeSection),
                        _buildDrawerItem(context, ref, NavSection.learning, activeSection),
                        _buildDrawerItem(context, ref, NavSection.travel, activeSection),
                        _buildDrawerItem(context, ref, NavSection.voiceAssistant, activeSection),
                        _buildDrawerItem(context, ref, NavSection.documents, activeSection),
                        _buildDrawerItem(context, ref, NavSection.imageGenerator, activeSection),
                        _buildDrawerItem(context, ref, NavSection.familyHub, activeSection),
                        _buildDrawerItem(context, ref, NavSection.kidsZone, activeSection),
                        _buildDrawerItem(context, ref, NavSection.seniorCare, activeSection),
                        const Divider(color: Colors.white12),
                        _buildDrawerItem(context, ref, NavSection.notifications, activeSection),
                        _buildDrawerItem(context, ref, NavSection.profile, activeSection),
                        _buildDrawerItem(context, ref, NavSection.settings, activeSection),
                        _buildDrawerItem(context, ref, NavSection.adminDashboard, activeSection),
                      ],
                    ),
                  ),

                  const Divider(color: Colors.white12, height: 1),

                  // Drawer Footer Profile & Logout Row
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.softPink.withAlpha(40),
                          child: const Icon(Icons.person, color: AppColors.softPink, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Text(
                                'Authenticated User',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                          onPressed: () async {
                            await AuthService.signOut();
                            if (!context.mounted) return;
                            Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    WidgetRef ref,
    NavSection section,
    NavSection activeSection,
  ) {
    final isSelected = activeSection == section;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.cyberCyan.withAlpha(35) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isSelected ? Border.all(color: AppColors.cyberCyan.withAlpha(120)) : null,
      ),
      child: ListTile(
        leading: Icon(
          section.icon,
          color: isSelected ? AppColors.cyberCyan : AppColors.textSecondary,
          size: 20,
        ),
        title: Text(
          section.title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onTap: () {
          Navigator.pop(context); // Close Drawer
          ref.read(activeNavSectionProvider.notifier).state = section;
        },
      ),
    );
  }
}
