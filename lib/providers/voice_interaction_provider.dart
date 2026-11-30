import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/voice_companions.dart';
import '../services/speech_recognition_service.dart';
import '../services/tts_coordinator.dart';
import '../repositories/ai_repository.dart';



/// Provider that orchestrates the full voice interaction flow.
import '../widgets/bot_animator.dart';

import 'voice_state_provider.dart';
import '../providers/app_providers.dart';


class VoiceInteractionNotifier extends StateNotifier<VoiceState> {

  // Added public method to control muting from UI.
  void setMuted(bool muted) => state = state.copyWith(muted: muted);


  final SpeechRecognitionService _speechService;
  final TTSCoordinator _ttsCoordinator;
  final AIRepository _aiRepo;

  VoiceInteractionNotifier(this._speechService, this._ttsCoordinator, this._aiRepo)
      : super(const VoiceState()) {
    // Initialise services.
    _init();
  }

  Future<void> _init() async {
    // Initialise speech service; permission status will be reflected via mic provider.
    await _speechService.initialize();
  }

  /// Called when the mic button is pressed.
  Future<void> toggleListening() async {
    if (state.botState == BotState.listening) {
      await _speechService.stop();
      state = state.copyWith(botState: BotState.idle);
    } else {
      // Ensure permission and availability.
      if (!_speechService.isAvailable || !_speechService.hasPermissionSync) return;
      state = state.copyWith(botState: BotState.listening);
      await _speechService.startListening((result) async {
        // Update transcript.
        state = state.copyWith(transcript: result);
        // Process AI response.
        await _processQuery(result);
      });
    }
  }

  Future<void> _processQuery(String query) async {
    // Transition to thinking.
    state = state.copyWith(botState: BotState.thinking);
    // Use AI repository to get streaming response.
    final stream = _aiRepo.streamMessageToAI(
      message: query,
      botPersona: botCompanionInfo[state.selectedIdentity]?.persona ?? 'nova',
      activeLifeMode: botCompanionInfo[state.selectedIdentity]?.lifeModeContext ?? 'default',
      history: const [],
    );
    await for (final chunk in stream) {
      // Update UI transcript of AI response.
      state = state.copyWith(transcript: '${state.transcript}\n$chunk');
      // Speak if not muted.
      if (!state.muted) {
        await _ttsCoordinator.speak(chunk, state.selectedIdentity);
      }
    }
    // Done speaking.
    state = state.copyWith(botState: BotState.idle);
  }

  /// Change the selected companion.
  void selectCompanion(BotIdentity identity) {
    state = state.copyWith(selectedIdentity: identity);
  }


  /// Process a text query directly (fallback when speech not available).
  Future<void> processTextQuery(String query) async {
    // Set state to thinking directly.
    state = state.copyWith(botState: BotState.thinking);
    await _processQuery(query);
  }

}

final voiceInteractionProvider = StateNotifierProvider<VoiceInteractionNotifier, VoiceState>((ref) {
  final speech = SpeechRecognitionService();
  final tts = TTSCoordinator();
  final aiRepo = ref.watch(aiRepositoryProvider);
  return VoiceInteractionNotifier(speech, tts, aiRepo);
});
