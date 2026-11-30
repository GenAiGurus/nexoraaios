import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/mascots/pinky_bot_widget.dart';
import '../widgets/universe/living_universe_background.dart';

class KidsZoneScreen extends StatefulWidget {
  const KidsZoneScreen({super.key});

  @override
  State<KidsZoneScreen> createState() => _KidsZoneScreenState();
}

class _KidsZoneScreenState extends State<KidsZoneScreen> {
  String? _bedtimeStory;
  bool _isGeneratingStory = false;

  void _generateStory() {
    setState(() => _isGeneratingStory = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isGeneratingStory = false;
          _bedtimeStory = '''
✨ THE ADVENTURES OF NOVA & PINKY IN STARLIGHT KINGDOM ✨

Once upon a time in a galaxy filled with sparkling cyan stars, Nova the brave blue robot and Pinky the cheerful pink mascot built a cosmic spaceship.

Together, they visited planet Rainbow, where flowers sang sweet lullabies and floating clouds served warm chocolate milk. Nova guided the ship with glowing headlights, while Pinky waved to friendly space butterflies!

They returned home safely, wrapped in cozy stardust blankets, ready for happy dreams. The End 🌟
''';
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
        title: const Text('Kids Zone (Ages 6+)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.softPink.withAlpha(140),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome to Kids Zone! 🎈', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('Bedtime stories, fun quizzes, drawing canvas, and math games with Pinky!', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    PinkyBotWidget(size: 110, customSpeech: "Let's play and learn! 🎨"),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Bedtime Story Generator Section
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_stories_rounded, color: AppColors.softPink),
                        SizedBox(width: 8),
                        Text('AI Bedtime Story Generator', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _isGeneratingStory ? null : _generateStory,
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.softPink),
                      icon: _isGeneratingStory ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome, color: Colors.white),
                      label: Text(_isGeneratingStory ? 'Creating Story...' : 'Generate New Bedtime Story', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    if (_bedtimeStory != null) ...[
                      const SizedBox(height: 16),
                      SelectableText(_bedtimeStory!, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.6)),
                    ],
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
