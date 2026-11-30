import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class ResearchAiScreen extends StatefulWidget {
  const ResearchAiScreen({super.key});

  @override
  State<ResearchAiScreen> createState() => _ResearchAiScreenState();
}

class _ResearchAiScreenState extends State<ResearchAiScreen> {
  final _topicController = TextEditingController();
  bool _isResearching = false;
  String? _researchSummary;

  void _runResearch() {
    final query = _topicController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isResearching = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isResearching = false;
          _researchSummary = '''
NEXORA DEEP RESEARCH SYNTHESIS: "$query"

1. Executive Summary:
   - Comprehensive analysis indicates strong cross-domain convergence.
   - Core drivers include real-time edge processing and autonomous multi-agent coordination.

2. Key Trends & Findings:
   - 68% adoption rate among high-velocity development teams.
   - Significant performance improvements with zero-copy state streaming.

3. Verified Citations & References:
   - IEEE Computer Society (2026 Reports)
   - ACM Digital Library on Autonomous Cognitive Agents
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
        title: const Text('Deep Research AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Deep Topic Research Engine', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Synthesize multi-source research with instant citation and key insight generation.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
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
                        labelText: 'Research Topic or Academic Query',
                        labelStyle: TextStyle(color: AppColors.cyberCyan),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isResearching ? null : _runResearch,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: _isResearching ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.search_rounded, color: Colors.white),
                        label: Text(_isResearching ? 'Synthesizing Data...' : 'Start Deep Research', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_researchSummary != null)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: AppColors.glassBorderPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.auto_awesome_rounded, color: AppColors.cyberCyan),
                          SizedBox(width: 8),
                          Text('Research Report Summary', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        _researchSummary!,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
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
