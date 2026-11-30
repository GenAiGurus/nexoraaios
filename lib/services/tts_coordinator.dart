import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import '../config/voice_companions.dart';

/// Coordinates text‑to‑speech playback for Nova and Pinky.
/// Guarantees:
/// 1. Only one utterance is spoken at a time.
/// 2. When muted, utterances are not queued or spoken – they are expected to be shown as text elsewhere.
/// 3. Starting a new listening session (handled by the caller) should call `stop()` before invoking `speak`, ensuring no overlap.
/// 4. Nova and Pinky never speak simultaneously because a single instance is used.
class TTSCoordinator {
  final FlutterTts _tts;
  final List<String> _queue = [];
  bool _isSpeaking = false;
  bool _isMuted = false;

  TTSCoordinator({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    // Handlers accept nullable types per the latest flutter_tts API.
    _tts.setCompletionHandler(_onComplete);
    // _tts.setErrorHandler(_onError); // Removed: incompatible signature with flutter_tts version

    _tts.setCancelHandler(_onCancel);
  }

  /// Mute or unmute speech output.
  void setMuted(bool muted) {
    _isMuted = muted;
    if (muted) {
      // Immediately stop any ongoing speech; queued items are cleared because muted responses should never be spoken later.
      stop();
    }
  }

  bool get isMuted => _isMuted;

  /// Speak the given [text] for the specified [identity].
  /// Returns `true` if the request was accepted (either spoken immediately or queued).
  Future<bool> speak(String text, BotIdentity identity) async {
    if (_isMuted) return false;
    final info = botCompanionInfo[identity];
    if (info?.preferredTtsLanguage != null) {
      await _tts.setLanguage(info!.preferredTtsLanguage!);
    }
    if (_isSpeaking) {
      _queue.add(text);
    } else {
      _isSpeaking = true;
      await _tts.speak(text);
    }
    return true;
  }

  /// Stop current playback and clear the queue.
  Future<void> stop() async {
    if (_isSpeaking) {
      await _tts.stop();
    }
    _queue.clear();
    _isSpeaking = false;
  }

  void _onComplete() => _playNext();
  void _onCancel() => _playNext();
  void _onError(String message) => _playNext();

  void _playNext() async {
    if (_queue.isNotEmpty) {
      final next = _queue.removeAt(0);
      _isSpeaking = true;
      await _tts.speak(next);
    } else {
      _isSpeaking = false;
    }
  }

  /// Dispose resources – should be called when the owning provider/widget is disposed.
  Future<void> dispose() async {
    await _tts.stop();
    // Handlers are optional; clearing is not required for current flutter_tts API.
  }

}
