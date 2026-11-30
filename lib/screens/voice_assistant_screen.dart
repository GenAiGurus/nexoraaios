import 'package:flutter/material.dart';
import '../widgets/voice_control_panel.dart';

class VoiceAssistantScreen extends StatelessWidget {
  const VoiceAssistantScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Voice Assistant'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const VoiceControlPanel(),
    );
  }
}
