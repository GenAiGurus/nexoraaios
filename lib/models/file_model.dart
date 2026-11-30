import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_constants.dart';
import 'nexora_models.dart';

/// Model representing an uploaded file with metadata.
class FileModel extends Auditable {
  final String id; // Firestore document ID
  final String downloadUrl;
  final String storagePath;
  final String fileName;
  final int fileSizeBytes;
  final String category;
  final DateTime uploadedAt;

  FileModel({
    required this.id,
    required this.downloadUrl,
    required this.storagePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.category,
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

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = {
      'downloadUrl': downloadUrl,
      'storagePath': storagePath,
      'fileName': fileName,
      'fileSizeBytes': fileSizeBytes,
      'category': category,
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

  factory FileModel.fromMap(Map<String, dynamic> map, String docId) {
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

    return FileModel(
      id: docId,
      downloadUrl: map['downloadUrl'] as String? ?? '',
      storagePath: map['storagePath'] as String? ?? '',
      fileName: map['fileName'] as String? ?? '',
      fileSizeBytes: map['fileSizeBytes'] as int? ?? 0,
      category: map['category'] as String? ?? '',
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
