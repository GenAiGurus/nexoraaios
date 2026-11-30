import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../repositories/base_repository.dart';
import '../repositories/ai_repository.dart';
import '../repositories/user_repository.dart';
import '../services/firestore_service.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';

/// Available Life Modes in NEXORA Ecosystem
enum LifeMode {
  kids,
  students,
  teachers,
  professionals,
  parents,
  seniorCitizens,
  entrepreneurs,
  contentCreators,
}

extension LifeModeExtension on LifeMode {
  String get displayName {
    switch (this) {
      case LifeMode.kids:
        return 'Kids Zone (6+)';
      case LifeMode.students:
        return 'Student & Scholar';
      case LifeMode.teachers:
        return 'Educator & Teacher';
      case LifeMode.professionals:
        return 'Working Professional';
      case LifeMode.parents:
        return 'Parent & Family';
      case LifeMode.seniorCitizens:
        return 'Senior Companion';
      case LifeMode.entrepreneurs:
        return 'Entrepreneur & Founder';
      case LifeMode.contentCreators:
        return 'Content Creator';
    }
  }

  String get description {
    switch (this) {
      case LifeMode.kids:
        return 'Fun quizzes, educational games, bedtime story creator, drawing assistant.';
      case LifeMode.students:
        return 'Smart notes, homework helper, flashcards, mind maps, DSA practice.';
      case LifeMode.teachers:
        return 'Lesson plans, question paper generator, presentation templates.';
      case LifeMode.professionals:
        return 'Meeting summaries, email composer, calendar sync, project task board.';
      case LifeMode.parents:
        return 'Shared family calendar, meal planner, chore manager, emergency contacts.';
      case LifeMode.seniorCitizens:
        return 'Large text mode, pill reminders, voice-first shortcuts, SOS button.';
      case LifeMode.entrepreneurs:
        return 'Pitch decks, AI tax estimator, financial projections, team workspaces.';
      case LifeMode.contentCreators:
        return 'AI image gen, video scripts, social media copy, trend analyzer.';
    }
  }

  IconData get icon {
    switch (this) {
      case LifeMode.kids:
        return Icons.child_care_rounded;
      case LifeMode.students:
        return Icons.school_rounded;
      case LifeMode.teachers:
        return Icons.menu_book_rounded;
      case LifeMode.professionals:
        return Icons.work_rounded;
      case LifeMode.parents:
        return Icons.family_restroom_rounded;
      case LifeMode.seniorCitizens:
        return Icons.elderly_rounded;
      case LifeMode.entrepreneurs:
        return Icons.rocket_launch_rounded;
      case LifeMode.contentCreators:
        return Icons.video_library_rounded;
    }
  }
}

// 1. Repository Providers
final aiRepositoryProvider = Provider<AIRepository>((ref) => AIRepositoryImpl());
final userRepositoryProvider = Provider<UserRepository>((ref) => UserRepositoryImpl());
final genericRepositoryProvider = Provider.family<BaseRepository<dynamic>, Type>((ref, type) {
  throw UnsupportedError('Repository for $type not registered');
});

// 2. Auth State Stream Provider
final authStateProvider = StreamProvider<User?>((ref) {
  if (!FirebaseService.isInitialized) return Stream.value(null);
  try {
    return AuthService.authStateChanges;
  } catch (e) {
    return Stream.value(null);
  }
});

// 3. User Profile Stream Provider
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value(null);
  return FirestoreService.userProfileStream(authUser.uid);
});

// 4. Reactive Firestore Data Providers
final notesStreamProvider = StreamProvider<List<NoteModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.notesStream(authUser.uid);
});

final calendarStreamProvider = StreamProvider<List<CalendarEventModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.calendarEventsStream(authUser.uid);
});

final tasksStreamProvider = StreamProvider<List<ProjectTaskModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.tasksStream(authUser.uid);
});

final projectsStreamProvider = StreamProvider<List<ProjectModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.projectsStream(authUser.uid);
});

final documentsStreamProvider = StreamProvider<List<DocumentModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.documentsStream(authUser.uid);
});

final medicinesStreamProvider = StreamProvider<List<HealthMedicineModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.medicinesStream(authUser.uid);
});

final shoppingStreamProvider = StreamProvider<List<FamilyShoppingItemModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.shoppingStream(authUser.uid);
});

final governmentDocsStreamProvider = StreamProvider<List<GovernmentDocModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.governmentDocsStream(authUser.uid);
});

final travelTripsStreamProvider = StreamProvider<List<TravelTripModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.travelTripsStream(authUser.uid);
});

final notificationsStreamProvider = StreamProvider<List<NotificationModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.notificationsStream(authUser.uid);
});

final financeStreamProvider = StreamProvider<List<FinanceRecordModel>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value([]);
  return FirestoreService.financeStream(authUser.uid);
});

final healthStreamProvider = StreamProvider<HealthSummaryModel?>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value(null);
  return FirestoreService.healthStream(authUser.uid);
});

// 5. Life Mode State Provider
final lifeModeProvider = StateProvider<LifeMode>((ref) => LifeMode.professionals);

// 6. Navigation State Provider
final currentNavIndexProvider = StateProvider<int>((ref) => 0);

// 7. Theme Mode Provider
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

// 8. Accessibility High Contrast & Text Size
final highContrastProvider = StateProvider<bool>((ref) => false);
final largeTextProvider = StateProvider<bool>((ref) => false);

// 9. Navigation Drawer State Provider
final drawerOpenProvider = StateProvider<bool>((ref) => false);
