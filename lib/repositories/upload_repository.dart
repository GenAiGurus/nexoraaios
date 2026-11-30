import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/file_model.dart';
import '../services/storage_service.dart';

/// Repository handling file uploads, deletions, and replacements.
class UploadRepository {
  /// Upload a file to Firebase Storage and persist its metadata in Firestore.
  /// Returns a [FileModel] representing the stored file.
  static Future<FileModel?> uploadFile({
    required String uid,
    required StorageCategory category,
    required String fileName,
    required Uint8List fileBytes,
    Function(double)? onProgress,
  }) async {
    // Upload to Firebase Storage
    final storageResult = await StorageService.uploadFile(
      uid: uid,
      category: category,
      fileName: fileName,
      fileBytes: fileBytes,
      onProgress: onProgress,
    );
    if (storageResult == null) return null;

    // Build FileModel metadata
    final now = DateTime.now();
    final fileModel = FileModel(
      id: '', // will be set by Firestore
      downloadUrl: storageResult.downloadUrl,
      storagePath: storageResult.storagePath,
      fileName: storageResult.fileName,
      fileSizeBytes: storageResult.fileSizeBytes,
      category: storageResult.category,
      uploadedAt: storageResult.uploadedAt,
      createdAt: now,
      updatedAt: now,
      createdBy: uid,
      updatedBy: uid,
    );

    // Persist metadata in Firestore under users/{uid}/files
    final docRef = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('files')
        .add(fileModel.toMap());
    // Return model with generated ID
    return fileModel.copyWith(id: docRef.id);
  }

  /// Delete a file both from Storage and its Firestore metadata.
  /// [fileId] is the Firestore document ID in the users/{uid}/files collection.
  static Future<bool> deleteFile({
    required String uid,
    required String fileId,
  }) async {
    try {
      // Retrieve Firestore document to get storagePath
      final docSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('files')
          .doc(fileId)
          .get();
      if (!docSnap.exists) return false;
      final data = docSnap.data() as Map<String, dynamic>;
      final storagePath = data['storagePath'] as String? ?? '';

      // Delete from Storage
      await StorageService.deleteFile(uid, storagePath, fileId);

      // Delete Firestore metadata
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('files')
          .doc(fileId)
          .delete();
      return true;
    } catch (e) {
      debugPrint('[UploadRepository] Delete error: $e');
      return false;
    }
  }

  /// Replace an existing file with a new one.
  /// Returns the new [FileModel] on success.
  static Future<FileModel?> replaceFile({
    required String uid,
    required String fileId,
    required StorageCategory category,
    required String fileName,
    required Uint8List fileBytes,
    Function(double)? onProgress,
  }) async {
    // Delete the old file (both storage and Firestore entry)
    await deleteFile(uid: uid, fileId: fileId);
    // Upload the new file; a new Firestore document will be created
    return await uploadFile(
      uid: uid,
      category: category,
      fileName: fileName,
      fileBytes: fileBytes,
      onProgress: onProgress,
    );
  }
}

// Extension to facilitate copying FileModel with a new id.
extension FileModelCopy on FileModel {
  FileModel copyWith({
    String? id,
    String? downloadUrl,
    String? storagePath,
    String? fileName,
    int? fileSizeBytes,
    String? category,
    DateTime? uploadedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
    bool? isDeleted,
    DateTime? deletedAt,
    String? deletedBy,
  }) {
    return FileModel(
      id: id ?? this.id,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      storagePath: storagePath ?? this.storagePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      category: category ?? this.category,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
    );
  }
}
