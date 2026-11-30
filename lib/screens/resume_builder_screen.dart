import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _skillsController = TextEditingController();
  final _summaryController = TextEditingController();
  bool _isGenerating = false;
  String? _generatedResume;

  void _generateResume() {
    if (_nameController.text.isEmpty) return;
    setState(() => _isGenerating = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _generatedResume = '''
==================================================
${_nameController.text.toUpperCase()}
Target Role: ${_roleController.text.isNotEmpty ? _roleController.text : 'Software Engineer'}
==================================================

EXECUTIVE SUMMARY:
${_summaryController.text.isNotEmpty ? _summaryController.text : 'Results-driven professional with expertise in scalable software design, AI integrations, and team leadership.'}

CORE COMPETENCIES:
${_skillsController.text.isNotEmpty ? _skillsController.text : 'Flutter, Dart, Firebase, Python, REST APIs, System Architecture, UI/UX Design'}

EXPERIENCE HIGHLIGHTS:
• Led multi-platform application engineering with responsive UI systems.
• Architected real-time Cloud Firestore pipelines & AI companion workflows.
• Optimized app load speed by 40% with high efficiency state management.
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
        title: const Text('AI Resume Builder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Craft Your Professional Resume', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Input your details and let Nova AI structure a high-impact executive resume.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Full Name', labelStyle: TextStyle(color: AppColors.cyberCyan)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _roleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Target Job Title / Role', labelStyle: TextStyle(color: AppColors.cyberCyan)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _skillsController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Key Skills (comma separated)', labelStyle: TextStyle(color: AppColors.cyberCyan)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _summaryController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Career Summary / Goals', labelStyle: TextStyle(color: AppColors.cyberCyan)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isGenerating ? null : _generateResume,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan, padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: _isGenerating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.auto_awesome, color: Colors.black),
                        label: Text(_isGenerating ? 'AI Generating...' : 'Generate Executive Resume', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_generatedResume != null)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: AppColors.glassBorderPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.check_circle_rounded, color: AppColors.emeraldGreen),
                          SizedBox(width: 8),
                          Text('Generated Resume Preview', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SelectableText(
                        _generatedResume!,
                        style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'monospace', fontSize: 12, height: 1.5),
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
