import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routes/app_router.dart';

enum NavSection {
  home,
  calendar,
  workspace,
  notes,
  aiChat,
  health,
  finance,
  government,
  learning,
  travel,
  profile,
  settings,
  adminDashboard,
  voiceAssistant,
  documents,
  documentAi,
  imageGenerator,
  imageGen,
  presentationResume,
  codeStudio,
  studyProductivity,
  lifestyleAi,
  familyHub,
  kidsZone,
  seniorCare,
  notifications,
}

extension NavSectionExtension on NavSection {
  String get route {
    switch (this) {
      case NavSection.home:
        return AppRoutes.home;
      case NavSection.calendar:
        return AppRoutes.calendar;
      case NavSection.workspace:
        return AppRoutes.workspace;
      case NavSection.notes:
        return AppRoutes.notes;
      case NavSection.aiChat:
        return AppRoutes.aiChat;
      case NavSection.health:
        return AppRoutes.medicineHealth;
      case NavSection.finance:
        return AppRoutes.financeTax;
      case NavSection.government:
        return AppRoutes.governmentServices;
      case NavSection.learning:
      case NavSection.studyProductivity:
        return AppRoutes.learningHub;
      case NavSection.travel:
      case NavSection.lifestyleAi:
        return AppRoutes.travelLifestyle;
      case NavSection.profile:
        return AppRoutes.profile;
      case NavSection.settings:
        return AppRoutes.settings;
      case NavSection.adminDashboard:
        return AppRoutes.adminDashboard;
      case NavSection.voiceAssistant:
        return AppRoutes.voiceAssistant;
      case NavSection.documents:
      case NavSection.documentAi:
        return AppRoutes.documents;
      case NavSection.imageGenerator:
      case NavSection.imageGen:
        return AppRoutes.imageGenerator;
      case NavSection.presentationResume:
        return AppRoutes.presentationBuilder;
      case NavSection.codeStudio:
        return AppRoutes.codeAssistant;
      case NavSection.familyHub:
        return AppRoutes.familyHub;
      case NavSection.kidsZone:
        return AppRoutes.kidsZone;
      case NavSection.seniorCare:
        return AppRoutes.seniorCare;
      case NavSection.notifications:
        return AppRoutes.notifications;
    }
  }

  String get title {
    switch (this) {
      case NavSection.home:
        return 'Dashboard';
      case NavSection.calendar:
        return 'Calendar';
      case NavSection.workspace:
        return 'Workspace';
      case NavSection.notes:
        return 'Notes';
      case NavSection.aiChat:
        return 'AI Chat';
      case NavSection.health:
        return 'Health';
      case NavSection.finance:
        return 'Finance';
      case NavSection.government:
        return 'Government';
      case NavSection.learning:
      case NavSection.studyProductivity:
        return 'Learning';
      case NavSection.travel:
      case NavSection.lifestyleAi:
        return 'Travel';
      case NavSection.profile:
        return 'Profile';
      case NavSection.settings:
        return 'Settings';
      case NavSection.adminDashboard:
        return 'Admin Dashboard';
      case NavSection.voiceAssistant:
        return 'Voice Studio';
      case NavSection.documents:
      case NavSection.documentAi:
        return 'Documents AI';
      case NavSection.imageGenerator:
      case NavSection.imageGen:
        return 'Image Generator';
      case NavSection.presentationResume:
        return 'Presentation & Resume';
      case NavSection.codeStudio:
        return 'Code Assistant';
      case NavSection.familyHub:
        return 'Family Hub';
      case NavSection.kidsZone:
        return 'Kids Zone';
      case NavSection.seniorCare:
        return 'Senior Care';
      case NavSection.notifications:
        return 'Notifications';
    }
  }

  IconData get icon {
    switch (this) {
      case NavSection.home:
        return Icons.grid_view_rounded;
      case NavSection.calendar:
        return Icons.calendar_month_rounded;
      case NavSection.workspace:
        return Icons.dashboard_customize_rounded;
      case NavSection.notes:
        return Icons.note_alt_rounded;
      case NavSection.aiChat:
        return Icons.smart_toy_rounded;
      case NavSection.health:
        return Icons.medical_services_rounded;
      case NavSection.finance:
        return Icons.account_balance_wallet_rounded;
      case NavSection.government:
        return Icons.account_balance_rounded;
      case NavSection.learning:
      case NavSection.studyProductivity:
        return Icons.menu_book_rounded;
      case NavSection.travel:
      case NavSection.lifestyleAi:
        return Icons.flight_takeoff_rounded;
      case NavSection.profile:
        return Icons.person_rounded;
      case NavSection.settings:
        return Icons.settings_rounded;
      case NavSection.adminDashboard:
        return Icons.admin_panel_settings_rounded;
      case NavSection.voiceAssistant:
        return Icons.mic_rounded;
      case NavSection.documents:
      case NavSection.documentAi:
        return Icons.description_rounded;
      case NavSection.imageGenerator:
      case NavSection.imageGen:
        return Icons.palette_rounded;
      case NavSection.presentationResume:
        return Icons.slideshow_rounded;
      case NavSection.codeStudio:
        return Icons.code_rounded;
      case NavSection.familyHub:
        return Icons.family_restroom_rounded;
      case NavSection.kidsZone:
        return Icons.child_care_rounded;
      case NavSection.seniorCare:
        return Icons.elderly_rounded;
      case NavSection.notifications:
        return Icons.notifications_rounded;
    }
  }
}

final activeNavSectionProvider = StateProvider<NavSection>((ref) => NavSection.home);
