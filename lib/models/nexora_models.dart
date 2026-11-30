// lib/models/nexora_models.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_constants.dart';

// Auditable mixin providing audit fields for all models.
class Auditable {
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String updatedBy;
  final bool isDeleted;
  final DateTime? deletedAt;
  final String? deletedBy;

  Auditable({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    this.isDeleted = false,
    this.deletedAt,
    this.deletedBy,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        createdBy = createdBy ?? '',
        updatedBy = updatedBy ?? '';

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }
}

class UserModel extends Auditable {
  final String uid;
  final String email;
  final String displayName;
  final String phone;
  final String photoUrl;
  final String aiNickname;
  final String language;
  final String themePreference;
  final String lifeMode;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phone = '',
    this.photoUrl = '',
    this.aiNickname = 'Nova',
    this.language = 'English',
    this.themePreference = 'dark',
    this.lifeMode = 'professionals',
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'uid': uid,
      'email': email,
      'fullName': displayName,
      'displayName': displayName,
      'phone': phone,
      'photoUrl': photoUrl,
      'aiNickname': aiNickname,
      'language': language,
      'themePreference': themePreference,
      'lifeMode': lifeMode,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return UserModel(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: (map['fullName'] ?? map['displayName'] ?? '') as String,
      phone: map['phone'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      aiNickname: map['aiNickname'] as String? ?? 'Nova',
      language: map['language'] as String? ?? 'English',
      themePreference: map['themePreference'] as String? ?? 'dark',
      lifeMode: map['lifeMode'] as String? ?? 'professionals',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? uid,
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? uid,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class ChatHistoryModel extends Auditable {
  final String id;
  final String userId;
  final String botName; // Nova or Pinky
  final String message;
  final bool isUser;
  final DateTime timestamp;

  final String? conversationId;

  ChatHistoryModel({
    required this.id,
    required this.userId,
    required this.botName,
    required this.message,
    required this.isUser,
    required this.timestamp,
    this.conversationId,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'userId': userId,
      'botName': botName,
      'message': message,
      'isUser': isUser,
      'timestamp': Timestamp.fromDate(timestamp),
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory ChatHistoryModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return ChatHistoryModel(
      id: docId,
      userId: map['userId'] as String? ?? '',
      botName: map['botName'] as String? ?? 'Nova',
      message: map['message'] as String? ?? '',
      isUser: map['isUser'] as bool? ?? false,
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : now,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class NoteModel extends Auditable {
  final String id;
  final String title;
  final String content;
  final String folder;
  final List<String> tags;
  final bool isPinned;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.folder,
    required this.tags,
    required this.isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'content': content,
      'folder': folder,
      'tags': tags,
      'isPinned': isPinned,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory NoteModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return NoteModel(
      id: docId,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      folder: map['folder'] as String? ?? 'General',
      tags: (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isPinned: map['isPinned'] as bool? ?? false,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class ProjectTaskModel extends Auditable {
  final String id;
  final String projectId;
  final String title;
  final String status; // To Do, In Progress, Review, Done
  final String assignedBot; // Nova or Pinky

  ProjectTaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.status,
    required this.assignedBot,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'projectId': projectId,
      'title': title,
      'status': status,
      'assignedBot': assignedBot,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory ProjectTaskModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return ProjectTaskModel(
      id: docId,
      projectId: map['projectId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      status: map['status'] as String? ?? 'To Do',
      assignedBot: map['assignedBot'] as String? ?? 'Nova',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class ProjectModel extends Auditable {
  final String id;
  final String title;
  final String description;
  final double progress;
  final String status;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'description': description,
      'progress': progress,
      'status': status,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return ProjectModel(
      id: docId,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] as String? ?? 'Active',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class DocumentModel extends Auditable {
  final String id;
  final String fileName;
  final String fileType;
  final String fileSize;
  final String summary;
  final DateTime uploadedAt;

  DocumentModel({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.summary,
    required this.uploadedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'fileName': fileName,
      'fileType': fileType,
      'fileSize': fileSize,
      'summary': summary,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory DocumentModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return DocumentModel(
      id: docId,
      fileName: map['fileName'] as String? ?? '',
      fileType: map['fileType'] as String? ?? 'PDF',
      fileSize: map['fileSize'] as String? ?? '0 KB',
      summary: map['summary'] as String? ?? '',
      uploadedAt: map['uploadedAt'] is Timestamp
          ? (map['uploadedAt'] as Timestamp).toDate()
          : now,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class CalendarEventModel extends Auditable {
  final String id;
  final String title;
  final String location;
  final DateTime startTime;
  final DateTime endTime;

  CalendarEventModel({
    required this.id,
    required this.title,
    required this.location,
    required this.startTime,
    required this.endTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'location': location,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory CalendarEventModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    DateTime start = now;
    DateTime end = now.add(const Duration(hours: 1));
    if (map['startTime'] is Timestamp) {
      start = (map['startTime'] as Timestamp).toDate();
    }
    if (map['endTime'] is Timestamp) {
      end = (map['endTime'] as Timestamp).toDate();
    }
    return CalendarEventModel(
      id: docId,
      title: map['title'] as String? ?? '',
      location: map['location'] as String? ?? '',
      startTime: start,
      endTime: end,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class HealthSummaryModel extends Auditable {
  final String id;
  final int steps;
  final double waterLiters;
  final double sleepHours;
  final String lastCheckup;

  HealthSummaryModel({
    required this.id,
    required this.steps,
    required this.waterLiters,
    required this.sleepHours,
    required this.lastCheckup,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'steps': steps,
      'waterLiters': waterLiters,
      'sleepHours': sleepHours,
      'lastCheckup': lastCheckup,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory HealthSummaryModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return HealthSummaryModel(
      id: docId,
      steps: map['steps'] as int? ?? 0,
      waterLiters: (map['waterLiters'] as num?)?.toDouble() ?? 0.0,
      sleepHours: (map['sleepHours'] as num?)?.toDouble() ?? 0.0,
      lastCheckup: map['lastCheckup'] as String? ?? 'None',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class HealthMedicineModel extends Auditable {
  final String id;
  final String medicineName;
  final String dosage;
  final String timing;
  final bool isTaken;

  HealthMedicineModel({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.timing,
    required this.isTaken,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'medicineName': medicineName,
      'dosage': dosage,
      'timing': timing,
      'isTaken': isTaken,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory HealthMedicineModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return HealthMedicineModel(
      id: docId,
      medicineName: map['medicineName'] as String? ?? '',
      dosage: map['dosage'] as String? ?? '',
      timing: map['timing'] as String? ?? '09:00 AM',
      isTaken: map['isTaken'] as bool? ?? false,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class FinanceRecordModel extends Auditable {
  final String id;
  final String title;
  final double amount;
  final String type; // Income, Expense
  final String category;
  final DateTime date;

  FinanceRecordModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': Timestamp.fromDate(date),
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory FinanceRecordModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    DateTime d = now;
    if (map['date'] is Timestamp) {
      d = (map['date'] as Timestamp).toDate();
    }
    return FinanceRecordModel(
      id: docId,
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] as String? ?? 'Expense',
      category: map['category'] as String? ?? 'General',
      date: d,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class NotificationModel extends Auditable {
  final String id;
  final String title;
  final String body;
  final String category;
  final bool isRead;
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isRead,
    required this.timestamp,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'body': body,
      'category': category,
      'isRead': isRead,
      'timestamp': Timestamp.fromDate(timestamp),
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return NotificationModel(
      id: docId,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      isRead: map['isRead'] as bool? ?? false,
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : now,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class FamilyShoppingItemModel extends Auditable {
  final String id;
  final String itemName;
  final String quantity;
  final bool isCompleted;

  FamilyShoppingItemModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'itemName': itemName,
      'quantity': quantity,
      'isCompleted': isCompleted,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory FamilyShoppingItemModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return FamilyShoppingItemModel(
      id: docId,
      itemName: map['itemName'] as String? ?? '',
      quantity: map['quantity'] as String? ?? '1',
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class GovernmentDocModel extends Auditable {
  final String id;
  final String docType;
  final String docNumber;
  final String status;
  final String holderName;

  GovernmentDocModel({
    required this.id,
    required this.docType,
    required this.docNumber,
    required this.status,
    required this.holderName,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'docType': docType,
      'docNumber': docNumber,
      'status': status,
      'holderName': holderName,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory GovernmentDocModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return GovernmentDocModel(
      id: docId,
      docType: map['docType'] as String? ?? 'Document',
      docNumber: map['docNumber'] as String? ?? '',
      status: map['status'] as String? ?? 'Verified',
      holderName: map['holderName'] as String? ?? '',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

class TravelTripModel extends Auditable {
  final String id;
  final String destination;
  final String startDate;
  final String endDate;
  final double budget;

  TravelTripModel({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'destination': destination,
      'startDate': startDate,
      'endDate': endDate,
      'budget': budget,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory TravelTripModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return TravelTripModel(
      id: docId,
      destination: map['destination'] as String? ?? '',
      startDate: map['startDate'] as String? ?? '',
      endDate: map['endDate'] as String? ?? '',
      budget: (map['budget'] as num?)?.toDouble() ?? 0.0,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

// ==================== Additional Models ====================

// Workspace Model – represents a collaborative workspace for a user.
class WorkspaceModel extends Auditable {
  final String id;
  final String name;
  final String description;
  final List<String> memberUids; // user IDs of members
  WorkspaceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.memberUids,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'name': name,
      'description': description,
      'memberUids': memberUids,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory WorkspaceModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return WorkspaceModel(
      id: docId,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      memberUids: (map['memberUids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

// Family Model – generic data for family related features.
class FamilyModel extends Auditable {
  final String id;
  final String name;
  final String role; // e.g., parent, child
  FamilyModel({
    required this.id,
    required this.name,
    required this.role,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'name': name,
      'role': role,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory FamilyModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return FamilyModel(
      id: docId,
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? '',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

// Kids Model – data specific to child users.
class KidsModel extends Auditable {
  final String id;
  final String name;
  final int age;
  KidsModel({
    required this.id,
    required this.name,
    required this.age,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'name': name,
      'age': age,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory KidsModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return KidsModel(
      id: docId,
      name: map['name'] as String? ?? '',
      age: map['age'] as int? ?? 0,
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

// Senior Care Model – data for senior care features.
class SeniorCareModel extends Auditable {
  final String id;
  final String title;
  final String description;
  SeniorCareModel({
    required this.id,
    required this.title,
    required this.description,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool isDeleted = false,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
          createdAt: createdAt,
          updatedAt: updatedAt,
          createdBy: createdBy,
          updatedBy: updatedBy,
          isDeleted: isDeleted,
          deletedAt: deletedAt,
          deletedBy: deletedBy,
        );

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'id': id,
      'title': title,
      'description': description,
      FirestoreConstants.createdAt: Timestamp.fromDate(createdAt),
      FirestoreConstants.updatedAt: Timestamp.fromDate(updatedAt),
      FirestoreConstants.createdBy: createdBy,
      FirestoreConstants.updatedBy: updatedBy,
      FirestoreConstants.isDeleted: isDeleted,
    };
    if (deletedAt != null) {
      map[FirestoreConstants.deletedAt] = Timestamp.fromDate(deletedAt!);
    }
    if (deletedBy != null) {
      map[FirestoreConstants.deletedBy] = deletedBy;
    }
    return map;
  }

  factory SeniorCareModel.fromMap(Map<String, dynamic> map, String docId) {
    final now = DateTime.now();
    DateTime created = map[FirestoreConstants.createdAt] is Timestamp
        ? (map[FirestoreConstants.createdAt] as Timestamp).toDate()
        : now;
    DateTime updated = map[FirestoreConstants.updatedAt] is Timestamp
        ? (map[FirestoreConstants.updatedAt] as Timestamp).toDate()
        : now;
    bool isDeleted = map[FirestoreConstants.isDeleted] as bool? ?? false;
    DateTime? deletedAt;
    if (map[FirestoreConstants.deletedAt] is Timestamp) {
      deletedAt = (map[FirestoreConstants.deletedAt] as Timestamp).toDate();
    }
    String? deletedBy = map[FirestoreConstants.deletedBy] as String?;
    return SeniorCareModel(
      id: docId,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      createdAt: created,
      updatedAt: updated,
      createdBy: map[FirestoreConstants.createdBy] as String? ?? '',
      updatedBy: map[FirestoreConstants.updatedBy] as String? ?? '',
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      deletedBy: deletedBy,
    );
  }
}

