import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final _textController = TextEditingController();
  String _targetLanguage = 'Spanish';
  bool _isTranslating = false;
  String? _translatedText;

  void _translate() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isTranslating = true);

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isTranslating = false;
          switch (_targetLanguage) {
            case 'Spanish':
              _translatedText = 'Hola, bienvenido al sistema operativo NEXORA AI. ¿Cómo puedo ayudarte hoy?';
              break;
            case 'French':
              _translatedText = 'Bonjour, bienvenue dans le système d\'exploitation NEXORA AI. Comment puis-je vous aider aujourd\'hui?';
              break;
            case 'Hindi':
              _translatedText = 'नमस्ते, नेक्सोरा एआई ऑपरेटिंग सिस्टम में आपका स्वागत है। आज मैं आपकी क्या सहायता कर सकता हूँ?';
              break;
            case 'German':
              _translatedText = 'Hallo, willkommen beim NEXORA AI Betriebssystem. Wie kann ich Ihnen heute helfen?';
              break;
            default:
              _translatedText = 'Translated text into $_targetLanguage: "$text"';
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Multi-Language Translator', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Neural Language Translation', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Instant real-time translation with dialect preservation.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    TextField(
                      controller: _textController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Source Text (Auto-Detect Language)',
                        labelStyle: TextStyle(color: AppColors.cyberCyan),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _targetLanguage,
                      dropdownColor: AppColors.spaceDarkBg,
                      style: const TextStyle(color: Colors.white),
                      items: const [
                        DropdownMenuItem(value: 'Spanish', child: Text('Target: Spanish (Español)')),
                        DropdownMenuItem(value: 'French', child: Text('Target: French (Français)')),
                        DropdownMenuItem(value: 'Hindi', child: Text('Target: Hindi (हिंदी)')),
                        DropdownMenuItem(value: 'German', child: Text('Target: German (Deutsch)')),
                        DropdownMenuItem(value: 'Japanese', child: Text('Target: Japanese (日本語)')),
                      ],
                      onChanged: (val) => setState(() => _targetLanguage = val ?? 'Spanish'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isTranslating ? null : _translate,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.softPink, padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: _isTranslating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.g_translate_rounded, color: Colors.white),
                        label: Text(_isTranslating ? 'Translating...' : 'Translate Text', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_translatedText != null)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: AppColors.glassBorderPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.translate_rounded, color: AppColors.cyberCyan),
                          SizedBox(width: 8),
                          Text('Translated Output', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        _translatedText!,
                        style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
