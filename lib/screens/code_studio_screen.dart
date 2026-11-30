import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import '../widgets/mascots/nova_bot_widget.dart';

class CodeStudioScreen extends StatefulWidget {
  const CodeStudioScreen({super.key});

  @override
  State<CodeStudioScreen> createState() => _CodeStudioScreenState();
}

class _CodeStudioScreenState extends State<CodeStudioScreen> {
  final TextEditingController _codePromptController = TextEditingController(
    text: 'Write a thread-safe Riverpod provider for stream cached AI responses in Flutter.',
  );
  bool _isGenerating = false;
  String _generatedCode = '';

  void _generateCode() {
    setState(() {
      _isGenerating = true;
      _generatedCode = '';
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _generatedCode = '''
import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiStreamResponseProvider = StreamProvider.autoDispose.family<String, String>((ref, prompt) async* {
  final aiService = ref.watch(aiServiceProvider);
  yield* aiService.streamChatResponse(prompt: prompt);
});
''';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                NovaBotWidget(size: 55),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nova Code Studio & Refactoring Engine',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Generate production Dart, Python, TypeScript, Rust & SQL with deep logic verification.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            GlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.glassBorderCyan,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomGlassTextField(
                    controller: _codePromptController,
                    label: 'Describe Code Functionality or Paste Snippet to Explain',
                    prefixIcon: Icons.code_rounded,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomGlassButton(
                          text: 'Generate Code',
                          icon: Icons.terminal_rounded,
                          isLoading: _isGenerating,
                          onTap: _generateCode,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomGlassButton(
                          text: 'Explain Code Logic',
                          icon: Icons.psychology_rounded,
                          isPrimary: false,
                          onTap: _generateCode,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_generatedCode.isNotEmpty) ...[
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                fillColor: Colors.black.withAlpha(160),
                borderColor: AppColors.cyberCyan,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.integration_instructions_rounded, color: AppColors.cyberCyan, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Generated Production Code',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded, color: AppColors.cyberCyan, size: 18),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Code copied to clipboard!')),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      _generatedCode,
                      style: const TextStyle(
                        color: AppColors.cyberCyan,
                        fontFamily: 'Courier',
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
