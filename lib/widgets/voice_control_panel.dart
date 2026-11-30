import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/voice_companions.dart';
import '../widgets/bot_animator.dart';
import '../providers/voice_state_provider.dart';
import '../providers/mic_permission_provider.dart';
import '../providers/voice_interaction_provider.dart';

/// UI panel for voice assistant controls.
class VoiceControlPanel extends ConsumerWidget {
  const VoiceControlPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceState = ref.watch(voiceStateProvider);
    final micPermission = ref.watch(micPermissionProvider);
    final interaction = ref.read(voiceInteractionProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Bot avatar with animation reflecting current state.
        BotAnimator(
          assetPath: voiceState.selectedIdentity == BotIdentity.nova
              ? 'assets/bots/blue_bot.png'
              : 'assets/bots/pink_bot.png',
          state: voiceState.botState,
          size: 140,
          isNova: voiceState.selectedIdentity == BotIdentity.nova,
        ),
        const SizedBox(height: 16),
        // Companion selector.
        DropdownButton<BotIdentity>(
          value: voiceState.selectedIdentity,
          onChanged: (id) {
            if (id != null) interaction.selectCompanion(id);
          },
          items: BotIdentity.values.map((id) {
            final info = botCompanionInfo[id]!;
            return DropdownMenuItem(
              value: id,
              child: Text(info.displayName),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Mute toggle.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Mute'),
            Switch(
              value: voiceState.muted,
              onChanged: (v) => interaction.setMuted(v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Transcript display.
        Expanded(
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                voiceState.transcript,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Mic button – disabled if unavailable or no permission.
        ElevatedButton.icon(
          icon: Icon(
            voiceState.botState == BotState.listening
                ? Icons.mic_off
                : Icons.mic,
          ),
          label: Text(
            voiceState.botState == BotState.listening ? 'Stop' : 'Listen',
          ),
          onPressed: (micPermission.isAvailable && micPermission.hasPermission)
              ? () => interaction.toggleListening()
              : null,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(24),
          ),
        ),
        const SizedBox(height: 24),
        // Fallback text input for unsupported platforms.
        if (!micPermission.isAvailable || !micPermission.hasPermission) ...[
          const Text('Speech not available – type your query:'),
          const SizedBox(height: 8),
          TextField(
            onSubmitted: (value) async {
              if (value.isNotEmpty) {
                // Directly process the typed query via provider.
                await interaction.processTextQuery(value);
              }
            },
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter query',
            ),
          ),

        ],
      ],
    );
  }
}
