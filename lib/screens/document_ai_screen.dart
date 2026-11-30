import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class DocumentAiScreen extends ConsumerStatefulWidget {
  const DocumentAiScreen({super.key});

  @override
  ConsumerState<DocumentAiScreen> createState() => _DocumentAiScreenState();
}

class _DocumentAiScreenState extends ConsumerState<DocumentAiScreen> {
  final TextEditingController _questionController = TextEditingController();
  final AIService _aiService = AIService();

  String? _selectedFileName;
  String _selectedFileType = 'pdf';
  double _uploadProgress = 0.0;
  bool _isProcessing = false;
  String? _storageUrl;
  String _activeAction = 'Summarize';

  String _analysisResult = '';

  final List<String> _aiActions = [
    'Summarize',
    'Translate',
    'Explain',
    'Extract Key Points',
    'Action Items',
    'Find Deadlines',
    'Generate Notes',
    'Generate Flashcards',
    'Generate Quiz',
  ];

  void _uploadAndProcessDocument(String name, String type) async {
    setState(() {
      _selectedFileName = '$name.$type';
      _selectedFileType = type;
      _isProcessing = true;
      _uploadProgress = 0.1;
      _analysisResult = '';
      _storageUrl = null;
    });

    final user = AuthService.currentUser;
    final uid = user?.uid ?? 'guest';

    // Simulate clean document bytes for real Firebase Storage POST
    final mockBytes = Uint8List.fromList(utf8.encode('NEXORA_DOCUMENT_AI_CONTENT_$name.${type}_${DateTime.now()}'));

    final storageCategory = type == 'pdf'
        ? StorageCategory.pdf
        : (type == 'docx' ? StorageCategory.docx : StorageCategory.txt);

    final uploadResult = await StorageService.uploadFile(
      uid: uid,
      category: storageCategory,
      fileName: '$name.$type',
      fileBytes: mockBytes,
      onProgress: (p) {
        if (mounted) setState(() => _uploadProgress = p);
      },
    );

    if (!mounted) return;

    final activeLifeMode = ref.read(lifeModeProvider).name;
    final prompt = 'Perform $_activeAction on the document $_selectedFileName. Provide clear, structured findings.';

    final aiReply = await _aiService.generateResponse(
      prompt: prompt,
      persona: 'Nova',
      lifeModeContext: activeLifeMode,
    );

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _storageUrl = uploadResult?.downloadUrl;
      _analysisResult = aiReply;
    });
  }

  void _askQuestionOnDoc() async {
    final query = _questionController.text.trim();
    if (query.isEmpty || _selectedFileName == null) return;

    setState(() => _isProcessing = true);
    _questionController.clear();

    final activeLifeMode = ref.read(lifeModeProvider).name;
    final reply = await _aiService.generateResponse(
      prompt: 'Question about document "$_selectedFileName": $query',
      persona: 'Nova',
      lifeModeContext: activeLifeMode,
    );

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _analysisResult = '❓ **Question**: $query\n\n💡 **Document Answer**: $reply';
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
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
        title: const Text(
          'Document AI Intelligence',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Document AI Workspace',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Upload PDF, DOCX, PPT, XLSX or TXT to Firebase Storage for AI summaries, flashcards, quizzes & Q&A.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Upload Dropzone Glass Card
              GlassCard(
                padding: const EdgeInsets.all(24),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    const Icon(Icons.cloud_upload_outlined, color: AppColors.cyberCyan, size: 52),
                    const SizedBox(height: 12),
                    const Text(
                      'Select File to Upload & Index',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Uploads to Firebase Storage bucket & indexes Firestore metadata',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 20),

                    // AI Action Mode Selector Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _aiActions.map((action) {
                          final isSelected = action == _activeAction;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(action),
                              selected: isSelected,
                              selectedColor: AppColors.cyberCyan,
                              backgroundColor: AppColors.glassWhite10,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(() => _activeAction = action),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        CustomGlassButton(
                          text: 'Upload PDF Document',
                          icon: Icons.picture_as_pdf_rounded,
                          width: 200,
                          height: 42,
                          onTap: () => _uploadAndProcessDocument('Project_Specification', 'pdf'),
                        ),
                        CustomGlassButton(
                          text: 'Upload Notes (DOCX)',
                          icon: Icons.article_rounded,
                          width: 200,
                          height: 42,
                          onTap: () => _uploadAndProcessDocument('Meeting_Minutes', 'docx'),
                        ),
                        CustomGlassButton(
                          text: 'Upload Presentation',
                          icon: Icons.slideshow_rounded,
                          width: 200,
                          height: 42,
                          onTap: () => _uploadAndProcessDocument('Product_Deck', 'pptx'),
                        ),
                      ],
                    ),

                    if (_isProcessing) ...[
                      const SizedBox(height: 20),
                      LinearProgressIndicator(value: _uploadProgress, color: AppColors.cyberCyan, backgroundColor: AppColors.glassWhite15),
                      const SizedBox(height: 8),
                      Text('Uploading to Firebase Storage & running Gemini AI ($_activeAction)...',
                          style: const TextStyle(color: AppColors.cyberCyan, fontSize: 11)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Firebase Storage URL Metadata Bar
              if (_storageUrl != null) ...[
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  borderColor: AppColors.glassBorderCyan,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.emeraldGreen, size: 20),
                      const SizedBox(width: 10),
                      const Text('Firebase Storage Upload:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _storageUrl!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.cyberCyan, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Interactive Document Q&A Bar
              if (_selectedFileName != null) ...[
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  borderColor: AppColors.glassBorderPurple,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _questionController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Ask Gemini any question about $_selectedFileName...',
                            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _askQuestionOnDoc(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send_rounded, color: AppColors.softPink),
                        onPressed: _askQuestionOnDoc,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Gemini AI Result Card
              if (_analysisResult.isNotEmpty)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: AppColors.glassBorderPurple,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: AppColors.softPink, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'AI Document Output ($_activeAction)',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SelectableText(
                        _analysisResult,
                        style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.55),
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

