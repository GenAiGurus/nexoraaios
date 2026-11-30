import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';

class PresentationResumeScreen extends StatefulWidget {
  const PresentationResumeScreen({super.key});

  @override
  State<PresentationResumeScreen> createState() => _PresentationResumeScreenState();
}

class _PresentationResumeScreenState extends State<PresentationResumeScreen> {
  final TextEditingController _topicController = TextEditingController(text: 'AI Agent Architecture for Enterprise SaaS');
  bool _isGenerating = false;
  String _generatedOutput = '';

  void _generateSlides() {
    setState(() {
      _isGenerating = true;
      _generatedOutput = '';
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _generatedOutput = '📊 AI Pitch Slide Deck Generated:\n\n'
            'Slide 1: Executive Summary & Nexora OS Vision\n'
            'Slide 2: Problem Statement - Fragmented AI Tools & High Latency\n'
            'Slide 3: Solution - Unified Glassmorphic AI Operating System with Mascots Nova & Pinky\n'
            'Slide 4: Technical Architecture - Flutter + Firebase + Riverpod State Management\n'
            'Slide 5: Financial Forecast & Scaling Roadmap (2026-2028)\n';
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
            const Text(
              'Presentation Generator & Resume Builder',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pinky creates high-impact pitch decks, keynote slide structure & ATS-optimized resumes in seconds.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),

            GlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.glassBorderPink,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomGlassTextField(
                    controller: _topicController,
                    label: 'Presentation Topic or Target Job Role',
                    prefixIcon: Icons.slideshow_rounded,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomGlassButton(
                          text: 'Generate Slide Deck',
                          icon: Icons.present_to_all_rounded,
                          isLoading: _isGenerating,
                          onTap: _generateSlides,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomGlassButton(
                          text: 'Build ATS Resume',
                          icon: Icons.badge_rounded,
                          isPrimary: false,
                          onTap: _generateSlides,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_generatedOutput.isNotEmpty) ...[
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Generated Presentation Deck Structure',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _generatedOutput,
                      style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    CustomGlassButton(
                      text: 'Export PPTX & PDF',
                      icon: Icons.file_download_rounded,
                      width: 200,
                      onTap: () {},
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
