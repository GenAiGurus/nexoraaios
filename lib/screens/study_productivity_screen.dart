import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';

class StudyProductivityScreen extends StatefulWidget {
  const StudyProductivityScreen({super.key});

  @override
  State<StudyProductivityScreen> createState() => _StudyProductivityScreenState();
}

class _StudyProductivityScreenState extends State<StudyProductivityScreen> {
  int _activeCardIndex = 0;

  final List<Map<String, String>> _flashcards = [
    {
      'question': 'What is Glassmorphism in UI Design?',
      'answer': 'A design trend featuring translucent frosting, specular gradient borders, blur filters, and vibrant neon background shadows.',
    },
    {
      'question': 'What are Nova and Pinky\'s roles in Nexora?',
      'answer': 'Nova handles logical tasks, coding, research, and planning. Pinky handles creative writing, design, ideas, and presentations.',
    },
    {
      'question': 'How does Riverpod state management enhance Flutter performance?',
      'answer': 'By decoupling state from the widget tree, enabling compile-safe reactivity, and eliminating context dependencies.',
    },
  ];

  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final currentCard = _flashcards[_activeCardIndex];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Study Assistant, Flashcards & Mind Maps',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Master complex subjects, generate spaced-repetition flashcards and interactive topic maps.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),

            // Interactive Flashcard Glass Card
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: GlassCard(
                  padding: const EdgeInsets.all(32),
                  borderColor: AppColors.glassBorderPurple,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Card ${_activeCardIndex + 1} of ${_flashcards.length}',
                            style: const TextStyle(color: AppColors.cyberCyan, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const Icon(Icons.school_rounded, color: AppColors.softPink),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        _showAnswer ? currentCard['answer']! : currentCard['question']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _showAnswer ? AppColors.softPink : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 36),
                      CustomGlassButton(
                        text: _showAnswer ? 'Hide Answer' : 'Flip Card to Reveal Answer',
                        isPrimary: !_showAnswer,
                        onTap: () {
                          setState(() => _showAnswer = !_showAnswer);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                            onPressed: _activeCardIndex > 0
                                ? () {
                                    setState(() {
                                      _activeCardIndex--;
                                      _showAnswer = false;
                                    });
                                  }
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                            onPressed: _activeCardIndex < _flashcards.length - 1
                                ? () {
                                    setState(() {
                                      _activeCardIndex++;
                                      _showAnswer = false;
                                    });
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
