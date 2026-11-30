import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'routes/app_router.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/documents_screen.dart';
import 'screens/email_ai_screen.dart';
import 'screens/family_screen.dart';
import 'screens/finance_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/government_services_screen.dart';
import 'screens/health_screen.dart';
import 'screens/home_screen.dart';
import 'screens/image_generator_screen.dart';
import 'screens/kids_zone_screen.dart';
import 'screens/learning_hub_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/ocr_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/pdf_ai_screen.dart';
import 'screens/presentation_builder_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/register_screen.dart';
import 'screens/research_ai_screen.dart';
import 'screens/resume_builder_screen.dart';
import 'screens/senior_care_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/translation_screen.dart';
import 'screens/travel_screen.dart';
import 'screens/voice_assistant_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/workspace_screen.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();

  runApp(
    const ProviderScope(
      child: NexoraApp(),
    ),
  );
}

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXORA - AI Life Companion & Operating System',
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return AppRoutes.createRoute(const SplashScreen());
          case AppRoutes.welcome:
            return AppRoutes.createRoute(const WelcomeScreen());
          case AppRoutes.login:
            return AppRoutes.createRoute(const LoginScreen());
          case AppRoutes.register:
            return AppRoutes.createRoute(const RegisterScreen());
          case AppRoutes.otp:
            return AppRoutes.createRoute(const OtpScreen());
          case AppRoutes.forgotPassword:
            return AppRoutes.createRoute(const ForgotPasswordScreen());
          case AppRoutes.profileSetup:
            return AppRoutes.createRoute(const ProfileSetupScreen());
          case AppRoutes.home:
            return AppRoutes.createRoute(const HomeScreen());
          case AppRoutes.dashboard:
            return AppRoutes.createRoute(const DashboardScreen());
          case AppRoutes.aiChat:
            return AppRoutes.createRoute(const AiChatScreen());
          case AppRoutes.voiceAssistant:
            return AppRoutes.createRoute(const VoiceAssistantScreen());
          case AppRoutes.workspace:
            return AppRoutes.createRoute(const WorkspaceScreen());
          case AppRoutes.notes:
            return AppRoutes.createRoute(const NotesScreen());
          case AppRoutes.documents:
            return AppRoutes.createRoute(const DocumentsScreen());
          case AppRoutes.calendar:
            return AppRoutes.createRoute(const CalendarScreen());
          case AppRoutes.tasks:
            return AppRoutes.createRoute(const TasksScreen());
          case AppRoutes.projects:
            return AppRoutes.createRoute(const ProjectsScreen());
          case AppRoutes.imageGenerator:
            return AppRoutes.createRoute(const ImageGeneratorScreen());
          case AppRoutes.resumeBuilder:
            return AppRoutes.createRoute(const ResumeBuilderScreen());
          case AppRoutes.presentationBuilder:
            return AppRoutes.createRoute(const PresentationBuilderScreen());
          case AppRoutes.ocr:
            return AppRoutes.createRoute(const OcrScreen());
          case AppRoutes.pdfAi:
            return AppRoutes.createRoute(const PdfAiScreen());
          case AppRoutes.researchAi:
            return AppRoutes.createRoute(const ResearchAiScreen());
          case AppRoutes.emailAi:
            return AppRoutes.createRoute(const EmailAiScreen());
          case AppRoutes.translation:
            return AppRoutes.createRoute(const TranslationScreen());
          case AppRoutes.learningHub:
          case AppRoutes.studyProductivity:
            return AppRoutes.createRoute(const LearningHubScreen());
          case AppRoutes.medicineHealth:
            return AppRoutes.createRoute(const HealthScreen());
          case AppRoutes.familyHub:
            return AppRoutes.createRoute(const FamilyScreen());
          case AppRoutes.kidsZone:
            return AppRoutes.createRoute(const KidsZoneScreen());
          case AppRoutes.seniorCare:
            return AppRoutes.createRoute(const SeniorCareScreen());
          case AppRoutes.financeTax:
            return AppRoutes.createRoute(const FinanceScreen());
          case AppRoutes.governmentServices:
            return AppRoutes.createRoute(const GovernmentServicesScreen());
          case AppRoutes.travelLifestyle:
            return AppRoutes.createRoute(const TravelScreen());
          case AppRoutes.notifications:
            return AppRoutes.createRoute(const NotificationsScreen());
          case AppRoutes.settings:
            return AppRoutes.createRoute(const SettingsScreen());
          case AppRoutes.profile:
            return AppRoutes.createRoute(const ProfileScreen());
          case AppRoutes.admin:
          case AppRoutes.adminDashboard:
            return AppRoutes.createRoute(const AdminDashboardScreen());
          default:
            return AppRoutes.createRoute(const HomeScreen());
        }
      },
    );
  }
}