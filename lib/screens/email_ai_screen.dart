import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class EmailAiScreen extends StatefulWidget {
  const EmailAiScreen({super.key});

  @override
  State<EmailAiScreen> createState() => _EmailAiScreenState();
}

class _EmailAiScreenState extends State<EmailAiScreen> {
  final _promptController = TextEditingController();
  String _selectedTone = 'Professional';
  bool _isDrafting = false;
  String? _draftedEmail;

  void _draftEmail() {
    if (_promptController.text.isEmpty) return;
    setState(() => _isDrafting = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isDrafting = false;
          _draftedEmail = '''
Subject: Project Update & Milestone Alignment - NEXORA AI

Dear Team / Recipient,

I hope this message finds you well.

I am writing regarding ${_promptController.text.trim()}. Our automated pipelines and design frameworks are fully aligned, ensuring smooth milestone delivery.

Please let me know if you would like to review the metrics during our next sync.

Best regards,
Commander (via NEXORA Email AI)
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
        title: const Text('Smart Email Assistant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI Email Draft & Reply Composer', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Compose polished, high-converting emails in any tone in seconds.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    TextField(
                      controller: _promptController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Email Context / Prompt',
                        labelStyle: TextStyle(color: AppColors.cyberCyan),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedTone,
                      dropdownColor: AppColors.spaceDarkBg,
                      style: const TextStyle(color: Colors.white),
                      items: const [
                        DropdownMenuItem(value: 'Professional', child: Text('Tone: Professional & Formal')),
                        DropdownMenuItem(value: 'Friendly', child: Text('Tone: Friendly & Casual')),
                        DropdownMenuItem(value: 'Urgent', child: Text('Tone: Urgent & Action Oriented')),
                      ],
                      onChanged: (val) => setState(() => _selectedTone = val ?? 'Professional'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isDrafting ? null : _draftEmail,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan, padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: _isDrafting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.send_rounded, color: Colors.black),
                        label: Text(_isDrafting ? 'Drafting Email...' : 'Draft Email Now', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (_draftedEmail != null)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: AppColors.glassBorderPink,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.mark_email_read_rounded, color: AppColors.softPink),
                          SizedBox(width: 8),
                          Text('Generated Draft Output', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        _draftedEmail!,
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
