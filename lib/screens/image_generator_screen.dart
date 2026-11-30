import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import '../repositories/ai_repository.dart';

class ImageGeneratorScreen extends StatefulWidget {
  const ImageGeneratorScreen({super.key});

  @override
  State<ImageGeneratorScreen> createState() => _ImageGeneratorScreenState();
}

class _ImageGeneratorScreenState extends State<ImageGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController(
    text: 'A futuristic glassmorphic cyberpunk AI assistant robot in deep space galaxy, photorealistic, 8k',
  );
  bool _isGenerating = false;
  String? _generatedImageUrl;
  String? _selectedStyle = 'Cyberpunk Glass';
  final List<String> _styles = ['Cyberpunk Glass', 'Photorealistic', 'Anime Digital Art', '3D Cute Render', 'Minimalist Tech'];

  final List<String> _sampleImages = [
    'assets/bots/blue_bot.png',
    'assets/bots/pink_bot.png',
  ];

  void _generateImage() async {
    setState(() => _isGenerating = true);
    final repo = AIRepositoryImpl();
    final url = await repo.generateImage(
      prompt: _promptController.text,
      style: _selectedStyle ?? 'Cyberpunk Glass',
    );
    if (!mounted) return;
    setState(() {
      _generatedImageUrl = url;
      _isGenerating = false;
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
              'AI Image Generator & Prompt Studio',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Transform your imagination into high-resolution visual art with Lumi Creative Engine.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            // Prompt Input Glass Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.glassBorderPink,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomGlassTextField(
                    controller: _promptController,
                    label: 'Prompt Description',
                    prefixIcon: Icons.auto_awesome,
                    hint: 'Describe the image you want to generate...',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Style Preset:',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _styles.map((style) {
                      final isSelected = style == _selectedStyle;
                      return ChoiceChip(
                        label: Text(style, style: TextStyle(color: isSelected ? Colors.white : AppColors.textSecondary, fontSize: 12)),
                        selected: isSelected,
                        selectedColor: AppColors.softPink,
                        backgroundColor: AppColors.glassWhite10,
                        onSelected: (_) => setState(() => _selectedStyle = style),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  CustomGlassButton(
                    text: 'Generate Art',
                    icon: Icons.brush_rounded,
                    isLoading: _isGenerating,
                    onTap: _generateImage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_generatedImageUrl != null) ...[
              const Text(
                'Generated Image',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _generatedImageUrl!,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) => const Center(child: Text('Failed to load image', style: TextStyle(color: Colors.white))),
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Generated Artwork Gallery',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Gallery Grid (sample assets)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemCount: _sampleImages.length,
              itemBuilder: (context, index) {
                return GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _sampleImages[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
