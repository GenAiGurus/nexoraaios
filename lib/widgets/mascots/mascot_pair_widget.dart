import 'package:flutter/material.dart';
import 'nova_bot_widget.dart';
import 'pinky_bot_widget.dart';

class MascotPairWidget extends StatelessWidget {
  final double botSize;
  final String? conversationBubbleText;

  const MascotPairWidget({
    super.key,
    this.botSize = 90,
    this.conversationBubbleText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (conversationBubbleText != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withAlpha(50)),
            ),
            child: Text(
              conversationBubbleText!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            NovaBotWidget(size: botSize),
            PinkyBotWidget(size: botSize),
          ],
        ),
      ],
    );
  }
}
