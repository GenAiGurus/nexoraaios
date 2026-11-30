import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../providers/navigation_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/responsive_helper.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_container.dart';
import '../widgets/navigation/desktop_right_panel.dart';
import '../widgets/navigation/desktop_sidebar.dart';
import '../widgets/navigation/glass_navigation_drawer.dart';
import '../widgets/universe/living_universe_background.dart';
import '../widgets/universe/mascot_sitting_pair.dart';

import 'admin_dashboard_screen.dart';
import 'ai_chat_screen.dart';
import 'calendar_screen.dart';
import 'documents_screen.dart';
import 'family_screen.dart';
import 'finance_screen.dart';
import 'government_services_screen.dart';
import 'health_screen.dart';
import 'image_generator_screen.dart';
import 'kids_zone_screen.dart';
import 'learning_hub_screen.dart';
import 'notes_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'senior_care_screen.dart';
import 'settings_screen.dart';
import 'travel_screen.dart';
import 'voice_assistant_screen.dart';
import 'workspace_screen.dart';

/// Phase 4 - Flagship Home Dashboard (Responsive Mobile & Web/Desktop Layout with Persistent Navigation Stack)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  int _getSectionIndex(NavSection section) {
    switch (section) {
      case NavSection.home:
        return 0;
      case NavSection.calendar:
        return 1;
      case NavSection.workspace:
        return 2;
      case NavSection.notes:
        return 3;
      case NavSection.aiChat:
        return 4;
      case NavSection.health:
        return 5;
      case NavSection.finance:
        return 6;
      case NavSection.government:
        return 7;
      case NavSection.learning:
      case NavSection.studyProductivity:
        return 8;
      case NavSection.travel:
      case NavSection.lifestyleAi:
        return 9;
      case NavSection.profile:
        return 10;
      case NavSection.settings:
        return 11;
      case NavSection.adminDashboard:
        return 12;
      case NavSection.voiceAssistant:
        return 13;
      case NavSection.documents:
      case NavSection.documentAi:
        return 14;
      case NavSection.imageGenerator:
      case NavSection.imageGen:
        return 15;
      case NavSection.familyHub:
        return 16;
      case NavSection.kidsZone:
        return 17;
      case NavSection.seniorCare:
        return 18;
      case NavSection.notifications:
        return 19;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLifeMode = ref.watch(lifeModeProvider);
    final activeSection = ref.watch(activeNavSectionProvider);
    final user = AuthService.currentUser;
    final displayName = user?.displayName ?? user?.email?.split('@').first ?? 'Commander';
    final isMobile = ResponsiveHelper.isMobile(context);
    final currentStackIndex = _getSectionIndex(activeSection);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.spaceDarkBg,
      drawer: isMobile ? const GlassNavigationDrawer() : null,
      appBar: isMobile
          ? PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: ClipRRect(
                child: Container(
                  color: AppColors.spaceDarkBg.withAlpha(180),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                          const SizedBox(width: 4),
                          Image.asset(
                            'assets/logo/nexora_logo.png',
                            width: 32,
                            height: 32,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.bolt,
                              color: AppColors.cyberCyan,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            activeSection == NavSection.home ? 'NEXORA' : activeSection.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
                                onPressed: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.notifications,
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.softPink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => ref.read(activeNavSectionProvider.notifier).state = NavSection.profile,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.cyberCyan.withAlpha(40),
                              child: const Icon(Icons.person, color: AppColors.cyberCyan, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: isMobile
          ? Container(
              decoration: BoxDecoration(
                color: AppColors.spaceDarkBg.withAlpha(220),
                border: Border(top: BorderSide(color: Colors.white.withAlpha(20))),
              ),
              child: BottomNavigationBar(
                currentIndex: activeSection == NavSection.home
                    ? 0
                    : activeSection == NavSection.aiChat
                        ? 1
                        : activeSection == NavSection.workspace
                            ? 2
                            : activeSection == NavSection.notifications
                                ? 3
                                : activeSection == NavSection.profile
                                    ? 4
                                    : 0,
                onTap: (index) {
                  switch (index) {
                    case 0:
                      ref.read(activeNavSectionProvider.notifier).state = NavSection.home;
                      break;
                    case 1:
                      ref.read(activeNavSectionProvider.notifier).state = NavSection.aiChat;
                      break;
                    case 2:
                      ref.read(activeNavSectionProvider.notifier).state = NavSection.workspace;
                      break;
                    case 3:
                      ref.read(activeNavSectionProvider.notifier).state = NavSection.notifications;
                      break;
                    case 4:
                      ref.read(activeNavSectionProvider.notifier).state = NavSection.profile;
                      break;
                  }
                },
                backgroundColor: Colors.transparent,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: AppColors.cyberCyan,
                unselectedItemColor: AppColors.textMuted,
                selectedFontSize: 11,
                unselectedFontSize: 11,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
                  BottomNavigationBarItem(icon: Icon(Icons.smart_toy_rounded), label: 'AI'),
                  BottomNavigationBarItem(icon: Icon(Icons.dashboard_customize_rounded), label: 'Workspace'),
                  BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded), label: 'Notifications'),
                  BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
                ],
              ),
            )
          : null,
      body: LivingUniverseBackground(
        starCount: 260,
        child: SafeArea(
          child: isMobile
              ? IndexedStack(
                  index: currentStackIndex,
                  children: [
                    _buildCenterDashboard(context, displayName, activeLifeMode),
                    const CalendarScreen(),
                    const WorkspaceScreen(),
                    const NotesScreen(),
                    const AiChatScreen(),
                    const HealthScreen(),
                    const FinanceScreen(),
                    const GovernmentServicesScreen(),
                    const LearningHubScreen(),
                    const TravelScreen(),
                    const ProfileScreen(),
                    const SettingsScreen(),
                    const AdminDashboardScreen(),
                    const VoiceAssistantScreen(),
                    const DocumentsScreen(),
                    const ImageGeneratorScreen(),
                    const FamilyScreen(),
                    const KidsZoneScreen(),
                    const SeniorCareScreen(),
                    const NotificationsScreen(),
                  ],
                )
              : Row(
                  children: [
                    const DesktopSidebar(),
                    Expanded(
                      child: IndexedStack(
                        index: currentStackIndex,
                        children: [
                          _buildCenterDashboard(context, displayName, activeLifeMode),
                          const CalendarScreen(),
                          const WorkspaceScreen(),
                          const NotesScreen(),
                          const AiChatScreen(),
                          const HealthScreen(),
                          const FinanceScreen(),
                          const GovernmentServicesScreen(),
                          const LearningHubScreen(),
                          const TravelScreen(),
                          const ProfileScreen(),
                          const SettingsScreen(),
                          const AdminDashboardScreen(),
                          const VoiceAssistantScreen(),
                          const DocumentsScreen(),
                          const ImageGeneratorScreen(),
                          const FamilyScreen(),
                          const KidsZoneScreen(),
                          const SeniorCareScreen(),
                          const NotificationsScreen(),
                        ],
                      ),
                    ),
                    const DesktopRightPanel(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCenterDashboard(BuildContext context, String name, LifeMode lifeMode) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Universal Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(60),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withAlpha(25)),
            ),
            child: Row(
              children: const [
                Icon(Icons.search_rounded, color: AppColors.cyberCyan, size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    style: TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Ask NEXORA AI, search docs, notes, or tools...',
                      hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Icon(Icons.tune_rounded, color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Greeting & Active Life Mode Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getTimeGreeting()}, $name 💙',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your ecosystem is active under ${lifeMode.displayName}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<LifeMode>(
                onSelected: (mode) {
                  ref.read(lifeModeProvider.notifier).state = mode;
                },
                color: AppColors.spaceCardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                itemBuilder: (context) {
                  return LifeMode.values.map((m) {
                    return PopupMenuItem(
                      value: m,
                      child: Row(
                        children: [
                          Icon(m.icon, size: 18, color: AppColors.cyberCyan),
                          const SizedBox(width: 8),
                          Text(m.displayName, style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ],
                      ),
                    );
                  }).toList();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.cyberCyan.withAlpha(35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cyberCyan),
                  ),
                  child: Row(
                    children: [
                      Icon(lifeMode.icon, size: 16, color: AppColors.cyberCyan),
                      const SizedBox(width: 6),
                      Text(
                        'Mode: ${lifeMode.name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down_rounded, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Nova & Pinky Mascot Pair Hero Banner Card
          Stack(
            clipBehavior: Clip.none,
            children: [
              GlassCard(
                borderRadius: 24,
                borderColor: AppColors.glassBorderCyan,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.cyberCyan.withAlpha(40),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'AI COMPANION ONLINE',
                              style: TextStyle(
                                color: AppColors.cyberCyan,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Nova & Lumi are ready to assist',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Ask questions, summarize documents, track medicine, or manage your workspace.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const MascotSittingPairWidget(botSize: 90),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Daily Focus & AI Suggestions Row
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 650) {
                return Column(
                  children: [
                    _buildDailyFocusCard(),
                    const SizedBox(height: 16),
                    _buildAISuggestionsCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildDailyFocusCard()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildAISuggestionsCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Quick Actions Grid
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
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
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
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
                          items: [],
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
                            items: [],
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
                          items: [],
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
                            items: [],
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
    );
  }

  Widget _buildDailyFocusCard() {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.glassBorderCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.center_focus_strong_rounded, color: AppColors.cyberCyan, size: 20),
              SizedBox(width: 8),
              Text(
                'Daily Focus',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '• Review medicine schedule for the family\n• Finalize Flutter web responsive layouts\n• Explore new DSA & AI learning modules',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestionsCard() {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.glassBorderPink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome_rounded, color: AppColors.softPink, size: 20),
              SizedBox(width: 8),
              Text(
                'AI Suggestions',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Nova suggests: "It\'s been 3 hours since your last water break. Stay hydrated!"',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
          ),
        ],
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
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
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