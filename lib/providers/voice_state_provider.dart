import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/voice_companions.dart';
import '../widgets/bot_animator.dart';

/// State representing the voice assistant UI.
class VoiceState {
  final BotState botState;
  final String transcript;
  final BotIdentity selectedIdentity;
  final bool muted;

  const VoiceState({
    this.botState = BotState.idle,
    this.transcript = '',
    this.selectedIdentity = BotIdentity.nova,
    this.muted = false,
  });

  VoiceState copyWith({
    BotState? botState,
    String? transcript,
    BotIdentity? selectedIdentity,
    bool? muted,
  }) =>
      VoiceState(
        botState: botState ?? this.botState,
        transcript: transcript ?? this.transcript,
        selectedIdentity: selectedIdentity ?? this.selectedIdentity,
        muted: muted ?? this.muted,
      );
}

class VoiceStateNotifier extends StateNotifier<VoiceState> {
  VoiceStateNotifier() : super(const VoiceState());

  void setBotState(BotState newState) => state = state.copyWith(botState: newState);
  void updateTranscript(String text) => state = state.copyWith(transcript: text);
  void selectIdentity(BotIdentity id) => state = state.copyWith(selectedIdentity: id);
  void setMuted(bool muted) => state = state.copyWith(muted: muted);
  void reset() => state = const VoiceState();
}

final voiceStateProvider = StateNotifierProvider<VoiceStateNotifier, VoiceState>((ref) => VoiceStateNotifier());
