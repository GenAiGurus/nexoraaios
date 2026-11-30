// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/nexora_models.dart';
import '../services/firestore_constants.dart';
import '../services/firebase_service.dart';
import '../repositories/base_repository.dart';
import '../utils/error_handler.dart';

/// Central service that provides typed CRUD and streaming operations for NEXORA collections.
class FirestoreService {
  // Firestore instance used by non‑repository queries
  static FirebaseFirestore? get _safeDb {
    if (!FirebaseService.isInitialized) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      debugPrint('[FirestoreService] FirebaseFirestore access notice: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Repository instances for each collection
  // ---------------------------------------------------------------------------
  static final BaseRepository<NoteModel> _noteRepo = BaseRepository<NoteModel>(
    collectionPathBuilder: (uid) => 'users/$uid/notes',
    fromMap: (data, docId) => NoteModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<CalendarEventModel> _calendarRepo =
      BaseRepository<CalendarEventModel>(
    collectionPathBuilder: (uid) => 'users/$uid/calendar',
    fromMap: (data, docId) => CalendarEventModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<ProjectTaskModel> _taskRepo =
      BaseRepository<ProjectTaskModel>(
    collectionPathBuilder: (uid) => 'users/$uid/tasks',
    fromMap: (data, docId) => ProjectTaskModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<ProjectModel> _projectRepo =
      BaseRepository<ProjectModel>(
    collectionPathBuilder: (uid) => 'users/$uid/projects',
    fromMap: (data, docId) => ProjectModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<DocumentModel> _documentRepo =
      BaseRepository<DocumentModel>(
    collectionPathBuilder: (uid) => 'users/$uid/documents',
    fromMap: (data, docId) => DocumentModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<ChatHistoryModel> _chatRepo =
      BaseRepository<ChatHistoryModel>(
    collectionPathBuilder: (uid) => 'users/$uid/chat_history',
    fromMap: (data, docId) => ChatHistoryModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<HealthMedicineModel> _medicineRepo =
      BaseRepository<HealthMedicineModel>(
    collectionPathBuilder: (uid) => 'users/$uid/medicines',
    fromMap: (data, docId) => HealthMedicineModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<FamilyShoppingItemModel> _shoppingRepo =
      BaseRepository<FamilyShoppingItemModel>(
    collectionPathBuilder: (uid) => 'users/$uid/shopping_items',
    fromMap: (data, docId) => FamilyShoppingItemModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<GovernmentDocModel> _governmentRepo =
      BaseRepository<GovernmentDocModel>(
    collectionPathBuilder: (uid) => 'users/$uid/government_docs',
    fromMap: (data, docId) => GovernmentDocModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<TravelTripModel> _travelRepo =
      BaseRepository<TravelTripModel>(
    collectionPathBuilder: (uid) => 'users/$uid/travel_trips',
    fromMap: (data, docId) => TravelTripModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<NotificationModel> _notificationRepo =
      BaseRepository<NotificationModel>(
    collectionPathBuilder: (uid) => 'users/$uid/notifications',
    fromMap: (data, docId) => NotificationModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  static final BaseRepository<FinanceRecordModel> _financeRepo =
      BaseRepository<FinanceRecordModel>(
    collectionPathBuilder: (uid) => 'users/$uid/finance',
    fromMap: (data, docId) => FinanceRecordModel.fromMap(data, docId),
    toMap: (model) => model.toMap(),
  );

  // Helper: generic paginated fetch
  static Future<List<T>> fetchGenericPage<T>(BaseRepository<T> repo, String uid,
      {DocumentSnapshot? startAfter, int limit = 20, String orderBy = 'updatedAt', bool descending = true}) async {
    return await repo.fetchPage(
      uid,
      startAfter: startAfter,
      limit: limit,
      orderBy: orderBy,
      descending: descending,
    );
  }

  // USER PROFILE --------------------------------------------------------------
  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final db = _safeDb;
    if (db == null) return null;
    final doc = await db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return doc.data() as Map<String, dynamic>;
  }

  static Future<bool> saveUserProfile({
    required String uid,
    required String fullName,
    required String email,
    String phone = '',
    String aiNickname = 'Nova',
    String language = 'English',
    String themePreference = 'dark',
    String lifeMode = 'professionals',
    String? photoUrl = '',
    bool isProfileComplete = true,
  }) async {
    final db = _safeDb;
    if (db == null) return true; // Local mode success
    try {
      final userModel = UserModel(
        uid: uid,
        email: email,
        displayName: fullName,
        phone: phone,
        aiNickname: aiNickname,
        language: language,
        themePreference: themePreference,
        lifeMode: lifeMode,
      );
      await db.collection('users').doc(uid).set(userModel.toMap(), SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveUserProfile error: $e');
      return false;
    }
  }

  static Stream<UserModel?> userProfileStream(String uid) {
    final db = _safeDb;
    if (db == null) return Stream.value(null);
    return db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists && snap.data() != null
            ? UserModel.fromMap(snap.data()!, snap.id)
            : null)
        .handleError((e, stack) {
      debugPrint('[FirestoreService] userProfileStream error: $e');
    });
  }

  static Future<bool> isProfileComplete(String uid) async {
    final db = _safeDb;
    if (db == null) return true;
    final res = await ErrorHandler.handle<bool>(
      () async {
        final doc = await db.collection('users').doc(uid).get();
        if (!doc.exists || doc.data() == null) return false;
        final data = doc.data() as Map<String, dynamic>;
        return (data['profileCompleted'] as bool?) ?? true;
      },
      context: 'isProfileComplete',
      fallback: true,
    );
    return res ?? true;
  }

  // NOTE REPOSITORY ------------------------------------------------------------
  static Stream<List<NoteModel>> notesStream(String uid) {
    final db = _safeDb;
    if (db == null) return Stream.value([]);
    return db
        .collection('users')
        .doc(uid)
        .collection(FirestoreConstants.notes)
        .where(FirestoreConstants.isDeleted, isEqualTo: false)
        .orderBy(FirestoreConstants.updatedAt, descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NoteModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  static Future<bool> saveNote(String uid, NoteModel note) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _noteRepo.save(uid, note, id: note.id.isEmpty ? null : note.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveNote error: $e');
      return false;
    }
  }

  // CALENDAR REPOSITORY --------------------------------------------------------
  static Stream<List<CalendarEventModel>> calendarEventsStream(String uid) {
    final db = _safeDb;
    if (db == null) return Stream.value([]);
    return db
        .collection(FirestoreConstants.users)
        .doc(uid)
        .collection(FirestoreConstants.calendar)
        .where(FirestoreConstants.isDeleted, isEqualTo: false)
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CalendarEventModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  static Future<bool> saveCalendarEvent(String uid, CalendarEventModel event) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _calendarRepo.save(uid, event, id: event.id.isEmpty ? null : event.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveCalendarEvent error: $e');
      return false;
    }
  }

  // TASK REPOSITORY -----------------------------------------------------------
  static Stream<List<ProjectTaskModel>> tasksStream(String uid) =>
      _taskRepo.streamAll(uid);

  static Future<List<ProjectTaskModel>> fetchTasksPage(String uid,
      {DocumentSnapshot? startAfter, int limit = 20}) async {
    final db = _safeDb;
    if (db == null) return [];
    Query query = db
        .collection(FirestoreConstants.users)
        .doc(uid)
        .collection(FirestoreConstants.tasks)
        .where('isDeleted', isEqualTo: false)
        .orderBy('updatedAt', descending: true)
        .limit(limit);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    return snap.docs
        .map((doc) => ProjectTaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  static Future<bool> deleteTask(String uid, String taskId) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      final docRef = db
          .collection(FirestoreConstants.users)
          .doc(uid)
          .collection(FirestoreConstants.tasks)
          .doc(taskId);
      await docRef.update({
        'isDeleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('[NEXORA Firestore] Delete task notice: $e');
      return false;
    }
  }

  static Future<bool> saveTask(String uid, ProjectTaskModel task) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _taskRepo.save(uid, task, id: task.id.isEmpty ? null : task.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveTask error: $e');
      return false;
    }
  }

  // PROJECT REPOSITORY --------------------------------------------------------
  static Stream<List<ProjectModel>> projectsStream(String uid) =>
      _projectRepo.streamAll(uid);

  static Future<bool> saveProject(String uid, ProjectModel project) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _projectRepo.save(uid, project, id: project.id.isEmpty ? null : project.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveProject error: $e');
      return false;
    }
  }

  // DOCUMENT REPOSITORY -------------------------------------------------------
  static Stream<List<DocumentModel>> documentsStream(String uid) =>
      _documentRepo.streamAll(uid, orderBy: 'uploadedAt', descending: true);

  static Future<bool> saveDocument(String uid, DocumentModel doc) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _documentRepo.save(uid, doc, id: doc.id.isEmpty ? null : doc.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveDocument error: $e');
      return false;
    }
  }

  // CHAT REPOSITORY -----------------------------------------------------------
  static Stream<List<ChatHistoryModel>> chatHistoryStream(String uid) =>
      _chatRepo.streamAll(uid, orderBy: 'timestamp');

  static Future<bool> saveChatMessage(String uid, ChatHistoryModel chat) async {
    final db = _safeDb;
    if (db == null) return true;
    return await ErrorHandler.handle<bool>(
      () async {
        await db
            .collection('users')
            .doc(uid)
            .collection('chat_history')
            .add(chat.toMap());
        return true;
      },
      context: 'saveChatMessage',
      fallback: false,
    ) ?? false;
  }

  // MEDICINE REPOSITORY ------------------------------------------------------
  static Stream<List<HealthMedicineModel>> medicinesStream(String uid) =>
      _medicineRepo.streamAll(uid);

  static Future<bool> saveMedicine(String uid, HealthMedicineModel med) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _medicineRepo.save(uid, med, id: med.id.isEmpty ? null : med.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveMedicine error: $e');
      return false;
    }
  }

  // SHOPPING REPOSITORY -------------------------------------------------------
  static Stream<List<FamilyShoppingItemModel>> shoppingStream(String uid) =>
      _shoppingRepo.streamAll(uid);

  static Future<bool> saveShoppingItem(String uid, FamilyShoppingItemModel item) async {
    final db = _safeDb;
    if (db == null) return true;
    try {
      await _shoppingRepo.save(uid, item, id: item.id.isEmpty ? null : item.id);
      return true;
    } catch (e) {
      debugPrint('[FirestoreService] saveShoppingItem error: $e');
      return false;
    }
  }

  // GOVERNMENT REPOSITORY -----------------------------------------------------
  static Stream<List<GovernmentDocModel>> governmentDocsStream(String uid) =>
      _governmentRepo.streamAll(uid);

  static Stream<List<TravelTripModel>> travelTripsStream(String uid) =>
      _travelRepo.streamAll(uid);

  static Future<List<TravelTripModel>> fetchTravelTripsPage(String uid,
      {DocumentSnapshot? startAfter, int limit = 20}) async {
    final db = _safeDb;
    if (db == null) return [];
    Query query = db
        .collection(FirestoreConstants.users)
        .doc(uid)
        .collection(FirestoreConstants.travel)
        .orderBy('startDate', descending: false)
        .limit(limit);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    final snap = await query.get();
    return snap.docs
        .map((doc) => TravelTripModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  static Future<bool> saveTrip(String uid, TravelTripModel trip) => saveTravelTrip(uid, trip);

  static Future<bool> saveTravelTrip(String uid, TravelTripModel trip) =>
      _travelRepo.save(uid, trip, id: trip.id.isEmpty ? null : trip.id);

  // NOTIFICATION REPOSITORY ---------------------------------------------------
  static Stream<List<NotificationModel>> notificationsStream(String uid) =>
      _notificationRepo.streamAll(uid, orderBy: 'timestamp', descending: true);

  // FINANCE REPOSITORY -------------------------------------------------------
  static Stream<List<FinanceRecordModel>> financeStream(String uid) =>
      _financeRepo.streamAll(uid, orderBy: 'date', descending: true);

  static Future<bool> saveFinanceRecord(String uid, FinanceRecordModel record) =>
      _financeRepo.save(uid, record, documentId: record.id.isEmpty ? null : record.id);

  // HEALTH SUMMARY ------------------------------------------------------------
  static Stream<HealthSummaryModel?> healthStream(String uid) {
    final db = _safeDb;
    if (db == null) return Stream.value(null);
    return db
        .collection('users')
        .doc(uid)
        .collection('health')
        .doc('summary')
        .snapshots()
        .map((snap) => (snap.exists && snap.data() != null)
            ? HealthSummaryModel.fromMap(snap.data()!, snap.id)
            : null)
        .handleError((e, stack) {
      debugPrint('[FirestoreService] healthStream error: $e');
    });
  }
}
