import '../models/nexora_models.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../services/azure_ai_service.dart';


// Abstract repository interface
abstract class AIRepository {
  Future<List<ChatHistoryModel>> getChatHistory(String uid);
  Future<void> saveChatMessage(ChatHistoryModel message);
  Future<String> generateImage(String prompt);

  Stream<String> streamMessageToAI({
    required String message,
    required String botPersona,
    required String activeLifeMode,
    List<Map<String, String>> history,
    String? attachmentBase64,
    String? attachmentMimeType,
  });
}

class AIRepositoryImpl implements AIRepository {
  final AzureAIService _azureService;
  final FirebaseAuth _auth;

  AIRepositoryImpl({FirebaseAuth? auth, AzureAIService? azureService})
      : _auth = auth ?? FirebaseAuth.instance,
        _azureService = azureService ?? AzureAIService();

  // No @override here because this method is not part of the AIRepository interface.
  Future<String> sendMessageToAI({
    required String message,
    required String botPersona,
    required String activeLifeMode,
    List<Map<String, String>> history = const [],
    required String userId,
    required String conversationId,
  }) async {
    // Verify Firebase auth state.
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated Firebase user.');
    }
    if (currentUser.isAnonymous) {
      throw Exception('Anonymous users are not allowed.');
    }
    if (currentUser.uid != userId) {
      throw Exception('Supplied userId does not match authenticated user.');
    }
    if (userId.isEmpty) {
      throw Exception('Guest users cannot call the AI backend.');
    }

    // Call Azure backend and propagate any errors.
    String reply;
    try {
      reply = await _azureService.generateResponse(
        history: history,
        prompt: message,
        persona: botPersona,
        lifeModeContext: activeLifeMode,
      );
    } catch (e) {
      debugPrint('[AIRepository] Azure service error: $e');
      rethrow;
    }

    // Persist user and AI messages atomically using a batch.
    final timestamp = Timestamp.now();
    final coll = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('chat_history');
    final userDoc = coll.doc(); // auto‑generated ID
    final aiDoc = coll.doc();

    final userMsg = ChatHistoryModel(
      id: userDoc.id,
      userId: userId,
      botName: botPersona,
      message: message,
      isUser: true,
      timestamp: timestamp.toDate(),
      conversationId: conversationId,
    );

    final aiMsg = ChatHistoryModel(
      id: aiDoc.id,
      userId: userId,
      botName: botPersona,
      message: reply,
      isUser: false,
      timestamp: timestamp.toDate(),
      conversationId: conversationId,
    );

    final batch = FirebaseFirestore.instance.batch();
    batch.set(userDoc, userMsg.toMap());
    batch.set(aiDoc, aiMsg.toMap());
    await batch.commit();

    return reply;
  }


  @override
  Future<List<ChatHistoryModel>> getChatHistory(String uid) async {
    // Verify authenticated user
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated Firebase user.');
    }
    if (currentUser.uid != uid) {
      throw FirebaseFunctionsException(
        code: 'unauthenticated',
        message: 'UID does not match authenticated user.',
      );
    }
    // Query Firestore for chat history ordered by timestamp descending
    final querySnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('chat_history')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .get();
    return querySnapshot.docs
        .map((doc) => ChatHistoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  @override
  Future<void> saveChatMessage(ChatHistoryModel message) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated Firebase user.');
    }
    if (currentUser.uid != message.userId) {
      throw FirebaseFunctionsException(
        code: 'unauthenticated',
        message: 'User ID mismatch when saving chat message.',
      );
    }
    final coll = FirebaseFirestore.instance
        .collection('users')
        .doc(message.userId)
        .collection('chat_history');
    final docRef = coll.doc(message.id.isEmpty ? null : message.id);
    await docRef.set(message.toMap());
  }

  @override
  Future<String> generateImage(String prompt, {String? style}) async {
    // Calls Azure AI service with a dedicated persona for image generation.
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated Firebase user.');
    }
    // Use a special persona or name that the Azure function recognises as image generation.
    // The backend is expected to return a field "imageUrl" in its response data.
    final reply = await _azureService.generateResponse(
      history: const [],
      prompt: prompt,
      persona: 'image_generator',
      lifeModeContext: style ?? 'default',
    );
    // Assume the reply is a JSON string containing an imageUrl field.
    // If the backend does not provide an image URL, we surface the limitation.
    try {
      final Map<String, dynamic> data = jsonDecode(reply) as Map<String, dynamic>;
      final url = data['imageUrl'] as String?;
      if (url == null || url.isEmpty) {
        throw StateError('Image generation succeeded but no imageUrl returned.');
      }
      return url;
    } catch (e) {
      // Propagate a clear error for UI to display honest limitation.
      throw StateError('Image generation not supported by backend: $e');
    }
  }

  @override
  Stream<String> streamMessageToAI({
    required String message,
    required String botPersona,
    required String activeLifeMode,
    List<Map<String, String>> history = const [],
    String? attachmentBase64,
    String? attachmentMimeType,
  }) {
    // Fallback to Azure service streaming implementation.
    return _azureService.streamChatResponse(
      history: history,
      prompt: message,
      persona: botPersona,
      lifeModeContext: activeLifeMode,
    );
  }
}
