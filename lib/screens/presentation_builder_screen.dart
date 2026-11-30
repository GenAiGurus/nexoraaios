import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class PresentationBuilderScreen extends StatefulWidget {
  const PresentationBuilderScreen({super.key});

  @override
  State<PresentationBuilderScreen> createState() => _PresentationBuilderScreenState();
}

class _PresentationBuilderScreenState extends State<PresentationBuilderScreen> {
  final _topicController = TextEditingController();
  final _slideCountController = TextEditingController(text: '5');
  bool _isGenerating = false;
  List<Map<String, String>> _slides = [];

  void _generateDeck() {
    if (_topicController.text.trim().isEmpty) return;
    setState(() => _isGenerating = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final topic = _topicController.text.trim();
        setState(() {
          _isGenerating = false;
          _slides = [
            {'title': 'Slide 1: Executive Overview', 'content': 'Introduction to $topic, market opportunity, and high-level strategy.'},
            {'title': 'Slide 2: Key Problem Statement', 'content': 'Analyzing key pain points and current industry inefficiencies regarding $topic.'},
            {'title': 'Slide 3: NEXORA AI Solution', 'content': 'Deploying real-time intelligent automation and living mascot companions.'},
            {'title': 'Slide 4: Implementation Roadmap', 'content': 'Phase 1: Core integration\nPhase 2: Platform scaling\nPhase 3: Global rollout.'},
            {'title': 'Slide 5: Expected Outcomes & ROI', 'content': 'Measurable 3x speed increase, automated workflow reduction, and enhanced UX.'},
          ];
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
        title: const Text('AI Presentation Builder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Generate AI Presentation Decks', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Enter a presentation topic to receive structured slide deck outlines instantaneously.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    TextField(
                      controller: _topicController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Presentation Subject / Pitch Topic',
                        labelStyle: TextStyle(color: AppColors.cyberCyan),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _slideCountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Number of Slides (Default: 5)',
                        labelStyle: TextStyle(color: AppColors.cyberCyan),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isGenerating ? null : _generateDeck,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.softPink, padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: _isGenerating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.slideshow_rounded, color: Colors.white),
                        label: Text(_isGenerating ? 'Building Slide Deck...' : 'Generate Deck Outline', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_slides.isNotEmpty) ...[
                const Text('Generated Slide Deck Outline', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        borderColor: AppColors.glassBorderPink,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(slide['title']!, style: const TextStyle(color: AppColors.cyberCyan, fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 6),
                            Text(slide['content']!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
