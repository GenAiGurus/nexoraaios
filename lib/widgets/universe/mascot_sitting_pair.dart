import 'package:flutter/material.dart';

import '../mascots/nova_bot_widget.dart';
import '../mascots/pinky_bot_widget.dart';

class MascotSittingPairWidget extends StatelessWidget {
  final double? botSize;

  const MascotSittingPairWidget({super.key, this.botSize});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final responsiveSize = botSize ?? (width >= 1024 ? 180.0 : width >= 600 ? 150.0 : 120.0);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          NovaBotWidget(
            size: responsiveSize,
            isInteractive: true,
          ),
          PinkyBotWidget(
            size: responsiveSize,
            isInteractive: true,
          ),
        ],
      ),
    );
  }
}
