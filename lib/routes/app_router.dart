import 'package:flutter/material.dart';

/// App Route Names & Navigation Generators for NEXORA
class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String profileSetup = '/profile-setup';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String aiChat = '/ai-chat';
  static const String voiceAssistant = '/voice-assistant';
  static const String workspace = '/workspace';
  static const String notes = '/notes';
  static const String documents = '/documents';
  static const String calendar = '/calendar';
  static const String tasks = '/tasks';
  static const String projects = '/projects';
  static const String imageGenerator = '/image-generator';
  static const String resumeBuilder = '/resume-builder';
  static const String presentationBuilder = '/presentation-builder';
  static const String ocr = '/ocr';
  static const String pdfAi = '/pdf-ai';
  static const String researchAi = '/research-ai';
  static const String emailAi = '/email-ai';
  static const String translation = '/translation';
  static const String codeAssistant = '/code-assistant';

  static const String studyProductivity = '/study-productivity';
  static const String careerHub = '/career-hub';
  static const String medicineHealth = '/medicine-health';
  static const String familyHub = '/family-hub';
  static const String kidsZone = '/kids-zone';
  static const String seniorCare = '/senior-care';
  static const String financeTax = '/finance-tax';
  static const String travelLifestyle = '/travel-lifestyle';
  static const String governmentServices = '/government-services';
  static const String learningHub = '/learning-hub';
  static const String lifestyleAi = '/lifestyle-ai';
  static const String notifications = '/notifications';

  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String admin = '/admin';
  static const String adminDashboard = '/admin-dashboard';

  /// Page Route Transition builder with smooth VisionOS fade & scale
  static PageRouteBuilder createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final scaleAnimation = Tween<double>(begin: 0.97, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}
