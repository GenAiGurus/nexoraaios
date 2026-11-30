// lib/services/azure_ai_service.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

/// Service that calls the Firebase Cloud Function `chat` which proxies to Azure AI.
/// The function expects a JSON payload:
///   { "messages": [{"role": "user", "content": "..."}, ...] }
/// and returns `{ "reply": "..." }`.
class AzureAIService {
  final HttpsCallable _callable = FirebaseFunctions.instance.httpsCallable('chat');

  /// Sends a list of messages and returns the AI reply as a plain string.
  /// If the function returns an error, a user‑friendly message is produced.
  Future<String> generateResponse({
    required List<Map<String, String>> history,
    required String prompt,
    required String persona,
    required String lifeModeContext,
  }) async {
    // Build the message list in the format the backend expects.
    final List<Map<String, String>> msgs = [];
    // Optional history (already in the same format)
    msgs.addAll(history);
    // Append the current user prompt.
    msgs.add({'role': 'user', 'content': prompt});

    try {
      final result = await _callable.call({
      'messages': msgs,
      'persona': persona,
      'lifeModeContext': lifeModeContext,
    });
      final data = result.data as Map<String, dynamic>? ?? {};
      final reply = data['reply'] as String? ?? '';
      return reply;
    } on FirebaseFunctionsException catch (e) {
      // Propagate the error to the caller (repository/UI)
      debugPrint('[AzureAIService] Callable error: ${e.code} – ${e.message}');
      rethrow;
    } catch (e) {
      // Unexpected errors – also propagate
      debugPrint('[AzureAIService] Unexpected error: $e');
      rethrow;
    }
  }

  /// For now we expose the same method for streaming use‑cases – it simply
  /// returns the full reply as a single‑element stream.
  Stream<String> streamChatResponse({
    required List<Map<String, String>> history,
    required String prompt,
    required String persona,
    required String lifeModeContext,
  }) async* {
    final reply = await generateResponse(
      history: history,
      prompt: prompt,
      persona: persona,
      lifeModeContext: lifeModeContext,
    );
    yield reply;
  }
}
