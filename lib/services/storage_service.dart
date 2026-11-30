import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'storage_constants.dart';

enum StorageCategory {
  image,
  pdf,
  docx,
  txt,
  excel,
  idProof,
  resume,
  presentation,
  prescription,
  insurance,
  government,
  profilePhoto,
  video,
  audio,
  zip,
}

class StorageUploadResult {
  final String downloadUrl;
  final String storagePath;
  final String fileName;
  final int fileSizeBytes;
  final String category;
  final DateTime uploadedAt;

  StorageUploadResult({
    required this.downloadUrl,
    required this.storagePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.category,
    required this.uploadedAt,
  });

  Map<String, dynamic> toMap() => {
        'downloadUrl': downloadUrl,
        'storagePath': storagePath,
        'fileName': fileName,
        'fileSizeBytes': fileSizeBytes,
        'category': category,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
      };
}

/// Firebase Storage Service for NEXORA Ecosystem
class StorageService {
  static String get _bucketName {
    try {
      final bucket = Firebase.app().options.storageBucket;
      if (bucket != null && bucket.isNotEmpty) return bucket;
    } catch (_) {}
    return 'nexora-ai-os.appspot.com';
  }

  /// Real file upload to Firebase Storage with progress tracking and Firestore metadata
  static Future<StorageUploadResult?> uploadFile({
    required String uid,
    required StorageCategory category,
    required String fileName,
    required Uint8List fileBytes,
    String? mimeType,
    Function(double progress)? onProgress,
  }) async {
    // Validate file size
    if (fileBytes.length > StorageConstants.maxFileSize) {
      debugPrint('[NEXORA Storage] File exceeds max size of ${StorageConstants.maxFileSize} bytes');
      return null;
    }
    final cleanUid = uid.isEmpty ? (FirebaseAuth.instance.currentUser?.uid ?? 'guest') : uid;
    final catName = category.name;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final cleanFileName = fileName.replaceAll(RegExp(r'[^\w\.-]'), '_');
    final storagePath = 'users/$cleanUid/$catName/${timestamp}_$cleanFileName';
    final encodedStoragePath = Uri.encodeComponent(storagePath);

    // Determine MIME type and validate against allowed list
    final resolvedMimeType = mimeType ?? _guessMimeType(fileName);
    if (!StorageConstants.isAllowed(catName, resolvedMimeType)) {
      debugPrint('[NEXORA Storage] MIME type $resolvedMimeType not allowed for category $catName');
      return null;
    }

    final url = Uri.parse(
        'https://firebasestorage.googleapis.com/v0/b/$_bucketName/o?name=$encodedStoragePath');

    HttpClient? client;
    int attempts = 0;
    const maxAttempts = 3;
    while (true) {
      try {
        client = HttpClient();
        final request = await client.postUrl(url);
        request.headers.set('Content-Type', resolvedMimeType);
        request.headers.set('Content-Length', fileBytes.length.toString());

        if (onProgress != null) onProgress(0.25);

        request.add(fileBytes);
        final response = await request.close();

        if (onProgress != null) onProgress(0.75);

        final responseBody = await response.transform(utf8.decoder).join();
        if (response.statusCode == 200 || response.statusCode == 201) {
          // Successful upload
          final data = jsonDecode(responseBody);
          final downloadToken = data['downloadTokens'] ?? '';
          final downloadUrl =
              'https://firebasestorage.googleapis.com/v0/b/$_bucketName/o/$encodedStoragePath?alt=media${downloadToken.isNotEmpty ? '\u0026token=$downloadToken' : ''}';

          final result = StorageUploadResult(
            downloadUrl: downloadUrl,
            storagePath: storagePath,
            fileName: fileName,
            fileSizeBytes: fileBytes.length,
            category: catName,
            uploadedAt: DateTime.now(),
          );

          // Save metadata to Firestore
          await FirebaseFirestore.instance
              .collection('users')
              .doc(cleanUid)
              .collection('documents')
              .add(result.toMap());

          if (onProgress != null) onProgress(1.0);
          return result;
        } else {
          debugPrint('[NEXORA Storage] Upload failed HTTP ${response.statusCode}: $responseBody');
          throw Exception('Upload failed');
        }
      } catch (e) {
        attempts++;
        debugPrint('[NEXORA Storage] Attempt $attempts failed: $e');
        if (attempts >= maxAttempts) {
          debugPrint('[NEXORA Storage] Max retry attempts reached');
          return null;
        }
        // Small delay before retry
        await Future.delayed(const Duration(seconds: 2));
      } finally {
        client?.close();
      }
    }
  }

  /// Delete object from Firebase Storage and metadata from Firestore
  static Future<bool> deleteFile(String uid, String storagePath, [String? docId]) async {
    final cleanUid = uid.isEmpty ? (FirebaseAuth.instance.currentUser?.uid ?? '') : uid;
    final encodedStoragePath = Uri.encodeComponent(storagePath);
    final url = Uri.parse(
        'https://firebasestorage.googleapis.com/v0/b/$_bucketName/o/$encodedStoragePath');

    try {
      final client = HttpClient();
      final request = await client.deleteUrl(url);
      await request.close();
      client.close();

      if (docId != null && docId.isNotEmpty && cleanUid.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(cleanUid)
            .collection('documents')
            .doc(docId)
            .delete();
      }
      return true;
    } catch (e) {
      debugPrint('[NEXORA Storage Delete Notice] $e');
      return false;
    }
  }

  /// Replace existing file in Firebase Storage
  static Future<StorageUploadResult?> replaceFile({
    required String uid,
    required String oldStoragePath,
    required StorageCategory category,
    required String fileName,
    required Uint8List fileBytes,
    String? docId,
  }) async {
    await deleteFile(uid, oldStoragePath, docId);
    return await uploadFile(
      uid: uid,
      category: category,
      fileName: fileName,
      fileBytes: fileBytes,
    );
  }

  static String _guessMimeType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.docx')) return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    if (lower.endsWith('.xlsx')) return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    if (lower.endsWith('.pptx')) return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    if (lower.endsWith('.txt')) return 'text/plain';
    return 'application/octet-stream';
  }
}
