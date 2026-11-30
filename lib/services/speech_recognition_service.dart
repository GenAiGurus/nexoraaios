import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_error.dart';

/// Service that encapsulates speech‑to‑text functionality.
///
/// - On **Windows** the `speech_to_text_windows` backend is used (verified in lock).
/// - On Android, iOS and Web the service reports *unavailable*; callers must fall back
///   to a text‑input widget.
class SpeechRecognitionService {
  final SpeechToText _speech;
  final bool Function() _platformCheck;

  bool _initialized = false;
  bool _available = false;
  bool _hasPermission = false;

  // Synchronous convenience getters
  bool get isAvailable => _initialized && _available;
  bool get hasPermissionSync => _hasPermission;

  // Async getter required by many callers
  Future<bool> get hasPermission async => await _speech.hasPermission;

  SpeechRecognitionService({SpeechToText? speech, bool Function()? platformCheck})
      : _speech = speech ?? SpeechToText(),
        _platformCheck = platformCheck ?? (() => Platform.isWindows && !kIsWeb);

  /// Initialise the speech recogniser.
  /// Returns `true` if the platform backend is present **and** initialisation succeeded.
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(SpeechRecognitionError error)? onError,
  }) async {
    if (!_platformCheck()) {
      _initialized = true;
      _available = false;
      _hasPermission = false;
      return false;
    }
    _available = await _speech.initialize(onStatus: onStatus, onError: onError);
    try {
      _hasPermission = await _speech.hasPermission;
    } catch (_) {
      _hasPermission = false;
    }
    _initialized = true;
    return _available;
  }

  /// Internal helper used by startListening to check permission.
  Future<bool> _canStartListening() async {
    if (!isAvailable) return false;
    return await hasPermission;
  }

  /// Start listening for speech. The caller supplies a callback that receives the
  /// recognised words whenever a result arrives.
  /// Returns `true` if listening started, `false` otherwise.
  Future<bool> startListening(void Function(String result) onResult) async {
    if (!await _canStartListening()) return false;
    return await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords),
    );
  }

  /// Stop the current listening session, if any.
  Future<void> stop() async {
    if (isAvailable) await _speech.stop();
  }

  /// Release resources. Should be called when the owning widget/provider is disposed.
  void dispose() {
    if (isAvailable) _speech.cancel();
  }
}
