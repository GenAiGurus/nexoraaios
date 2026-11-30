import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/speech_recognition_service.dart';

/// Holds microphone availability and permission status.
class MicPermissionState {
  final bool isAvailable;
  final bool hasPermission;
  const MicPermissionState({
    this.isAvailable = false,
    this.hasPermission = false,
  });

  MicPermissionState copyWith({bool? isAvailable, bool? hasPermission}) =>
      MicPermissionState(
        isAvailable: isAvailable ?? this.isAvailable,
        hasPermission: hasPermission ?? this.hasPermission,
      );
}

class MicPermissionNotifier extends StateNotifier<MicPermissionState> {
  final SpeechRecognitionService _service;
  MicPermissionNotifier(this._service) : super(const MicPermissionState());

  /// Initialise the speech recogniser and update availability.
  Future<void> initialize() async {
    final available = await _service.initialize();
    final permission = await _service.hasPermission;
    state = state.copyWith(isAvailable: available, hasPermission: permission);
  }

  /// Request permission (re‑initialises if needed).
  Future<void> requestPermission() async {
    // The service initialise already checks permission on Windows.
    await initialize();
  }
}

final micPermissionProvider = StateNotifierProvider<MicPermissionNotifier, MicPermissionState>((ref) {
  final service = SpeechRecognitionService();
  return MicPermissionNotifier(service);
});
