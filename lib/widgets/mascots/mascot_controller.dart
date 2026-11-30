import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MascotAction {
  idle,
  blink,
  smile,
  wave,
  breathing,
  floating,
  eyeMovement,
  think,
  listen,
  speak,
  celebrate,
  sleeping,
  softGlow,
  walk,
  pointing,
}

class MascotState {
  final MascotAction action;
  final Offset eyeLookOffset; // -1.0 to 1.0
  final bool isBlinking;
  final double floatOffset;
  final double glowIntensity;
  final String? speechBubble;
  final String? targetWidget;
  final Offset walkOffset;

  MascotState({
    this.action = MascotAction.idle,
    this.eyeLookOffset = Offset.zero,
    this.isBlinking = false,
    this.floatOffset = 0.0,
    this.glowIntensity = 1.0,
    this.speechBubble,
    this.targetWidget,
    this.walkOffset = Offset.zero,
  });

  MascotState copyWith({
    MascotAction? action,
    Offset? eyeLookOffset,
    bool? isBlinking,
    double? floatOffset,
    double? glowIntensity,
    String? speechBubble,
    String? targetWidget,
    Offset? walkOffset,
  }) {
    return MascotState(
      action: action ?? this.action,
      eyeLookOffset: eyeLookOffset ?? this.eyeLookOffset,
      isBlinking: isBlinking ?? this.isBlinking,
      floatOffset: floatOffset ?? this.floatOffset,
      glowIntensity: glowIntensity ?? this.glowIntensity,
      speechBubble: speechBubble ?? this.speechBubble,
      targetWidget: targetWidget ?? this.targetWidget,
      walkOffset: walkOffset ?? this.walkOffset,
    );
  }
}

class MascotControllerNotifier extends StateNotifier<MascotState> {
  MascotControllerNotifier() : super(MascotState());

  void setAction(MascotAction action, {String? speech, String? target, Offset? walkOffset}) {
    state = state.copyWith(
      action: action,
      speechBubble: speech,
      targetWidget: target,
      walkOffset: walkOffset ?? state.walkOffset,
    );
  }

  void speak(String text) {
    state = state.copyWith(action: MascotAction.speak, speechBubble: text);
  }

  void clearSpeech() {
    state = state.copyWith(speechBubble: null, action: MascotAction.idle);
  }

  void celebrate() {
    state = state.copyWith(action: MascotAction.celebrate, speechBubble: 'Awesome job! 🎉');
  }

  void walkTo(String widgetName, String speech, {Offset offset = Offset.zero}) {
    state = state.copyWith(
      action: MascotAction.walk,
      targetWidget: widgetName,
      speechBubble: speech,
      walkOffset: offset,
    );
  }

  void pointAt(String widgetName, String speech) {
    state = state.copyWith(
      action: MascotAction.pointing,
      targetWidget: widgetName,
      speechBubble: speech,
    );
  }

  void trackPointer(Offset localOffset, Size boundarySize) {
    if (boundarySize.width == 0 || boundarySize.height == 0) return;
    final dx = ((localOffset.dx - boundarySize.width / 2) / (boundarySize.width / 2)).clamp(-1.0, 1.0);
    final dy = ((localOffset.dy - boundarySize.height / 2) / (boundarySize.height / 2)).clamp(-1.0, 1.0);
    state = state.copyWith(eyeLookOffset: Offset(dx, dy), action: MascotAction.eyeMovement);
  }
}

final novaStateProvider = StateNotifierProvider<MascotControllerNotifier, MascotState>((ref) {
  return MascotControllerNotifier();
});

final pinkyStateProvider = StateNotifierProvider<MascotControllerNotifier, MascotState>((ref) {
  return MascotControllerNotifier();
});
