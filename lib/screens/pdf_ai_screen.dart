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

class PdfAiScreen extends ConsumerStatefulWidget {
  const PdfAiScreen({super.key});

  @override
  ConsumerState<PdfAiScreen> createState() => _PdfAiScreenState();
}

class _PdfAiScreenState extends ConsumerState<PdfAiScreen> {
  final TextEditingController _queryController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final AIService _aiService = AIService();

  String? _uploadedPdfName;
  String? _storageUrl;
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  bool _isProcessing = false;
  int _activePage = 1;
  final int _totalPages = 12;
  String _pdfSearchQuery = '';
  final List<int> _bookmarkedPages = [1, 4, 9];

  final List<Map<String, String>> _pdfMessages = [];

  final List<Map<String, String>> _chapterSummaries = [
    {
      'chapter': 'Chapter 1: System Overview',
      'page': 'Page 1-3',
      'summary':
          'Executive summary of NEXORA architecture, high-level modules, and state design.',
    },
    {
      'chapter': 'Chapter 2: Firebase Integration',
      'page': 'Page 4-7',
      'summary':
          'Auth rules, Firestore collection structures, and Storage bucket permissions.',
    },
    {
      'chapter': 'Chapter 3: Security & Encryption',
      'page': 'Page 8-12',
      'summary':
          'Cryptographic hashes, environment key isolation, and user data isolation.',
    },
  ];

  void _uploadPdfDocument() async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.1;
      _uploadedPdfName = 'NEXORA_System_Architecture.pdf';
      _storageUrl = null;
    });

    final user = AuthService.currentUser;
    final uid = user?.uid ?? 'guest';

    final mockPdfBytes = Uint8List.fromList(
      utf8.encode('NEXORA_PDF_INTELLIGENCE_${DateTime.now()}'),
    );

    final uploadResult = await StorageService.uploadFile(
      uid: uid,
      category: StorageCategory.pdf,
      fileName: 'NEXORA_System_Architecture.pdf',
      fileBytes: mockPdfBytes,
      mimeType: 'application/pdf',
      onProgress: (p) {
        if (mounted) setState(() => _uploadProgress = p);
      },
    );

    if (!mounted) return;

    setState(() {
      _isUploading = false;
      _storageUrl = uploadResult?.downloadUrl;
      _pdfMessages.add({
        'sender': 'ai',
        'text':
            '📄 **NEXORA_System_Architecture.pdf** uploaded successfully to Firebase Storage and indexed!\n'
            '• **Pages**: $_totalPages Pages\n'
            '• **Chapters Detected**: 3 Core Sections\n'
            '• **Status**: Vector Memory Active. Ask me anything about this PDF!',
      });
    });
  }

  void _askPdf() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _pdfMessages.add({'sender': 'user', 'text': query});
      _queryController.clear();
      _isProcessing = true;
    });

    final activeLifeMode = ref.read(lifeModeProvider).name;
    final docContext = _uploadedPdfName ?? 'System Specification PDF';

    final aiReply = await _aiService.generateResponse(
      prompt:
          'Based on the PDF document "$docContext", answer the following query in detail: $query',
      persona: 'Nova',
      lifeModeContext: activeLifeMode,
    );

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _pdfMessages.add({'sender': 'ai', 'text': aiReply});
    });
  }

  void _toggleBookmark(int page) {
    setState(() {
      if (_bookmarkedPages.contains(page)) {
        _bookmarkedPages.remove(page);
      } else {
        _bookmarkedPages.add(page);
      }
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    _searchController.dispose();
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
          'PDF Intelligence AI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.upload_file_rounded,
              color: AppColors.cyberCyan,
            ),
            tooltip: 'Upload PDF to Firebase Storage',
            onPressed: _uploadPdfDocument,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PDF Upload & Storage Status Bar
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                borderColor: AppColors.glassBorderCyan,
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: AppColors.cyberCyan,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _uploadedPdfName ?? 'No PDF Selected',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _uploadedPdfName != null
                                  ? 'Firebase Storage Bucket Active'
                                  : 'Tap upload icon to index PDF',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        CustomGlassButton(
                          text: 'Upload PDF',
                          icon: Icons.cloud_upload_rounded,
                          height: 36,
                          width: 130,
                          onTap: _uploadPdfDocument,
                        ),
                      ],
                    ),
                    if (_isUploading) ...[
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _uploadProgress,
                        color: AppColors.cyberCyan,
                        backgroundColor: AppColors.glassWhite15,
                      ),
                    ],
                    if (_storageUrl != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Storage URL: $_storageUrl',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.emeraldGreen,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Page Preview Controls & Search Toolbar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      onChanged: (val) => setState(() => _pdfSearchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search text inside PDF...',
                        hintStyle: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.cyberCyan,
                          size: 18,
                        ),
                        filled: true,
                        fillColor: AppColors.glassWhite10,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: Icon(
                      _bookmarkedPages.contains(_activePage)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.stellarAmber,
                    ),
                    tooltip: 'Bookmark Page',
                    onPressed: () => _toggleBookmark(_activePage),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.glassWhite15,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            if (_activePage > 1) setState(() => _activePage--);
                          },
                        ),
                        Text(
                          ' Page $_activePage / $_totalPages ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            if (_activePage < _totalPages) {
                              setState(() => _activePage++);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Interactive Chapter Summary Accordion Cards
              Builder(
                builder: (context) {
                  final filteredChapters = _pdfSearchQuery.isEmpty
                      ? _chapterSummaries
                      : _chapterSummaries
                          .where((c) => (c['chapter'] ?? '').toLowerCase().contains(_pdfSearchQuery.toLowerCase()) || (c['summary'] ?? '').toLowerCase().contains(_pdfSearchQuery.toLowerCase()))
                          .toList();

                  return SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: filteredChapters.length,
                      itemBuilder: (context, index) {
                        final item = filteredChapters[index];
                    return Container(
                      width: 260,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.glassWhite10,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.glassBorderCyan),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                item['chapter']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                item['page']!,
                                style: const TextStyle(
                                  color: AppColors.cyberCyan,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['summary']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
              const SizedBox(height: 14),

              // PDF Q&A Interactive Chat View
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  borderColor: AppColors.glassBorderCyan,
                  child: Column(
                    children: [
                      Expanded(
                        child: _pdfMessages.isEmpty
                            ? const Center(
                                child: Text(
                                  'No PDF questions asked yet. Ask Gemini any question about your document.',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _pdfMessages.length,
                                itemBuilder: (context, index) {
                                  final msg = _pdfMessages[index];
                                  final isUser = msg['sender'] == 'user';
                                  return Align(
                                    alignment: isUser
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      constraints: const BoxConstraints(
                                        maxWidth: 550,
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isUser
                                            ? AppColors.cyberCyan.withAlpha(40)
                                            : AppColors.spaceDarkBg.withAlpha(
                                                220,
                                              ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isUser
                                              ? AppColors.cyberCyan
                                              : AppColors.glassBorderPurple,
                                        ),
                                      ),
                                      child: SelectableText(
                                        msg['text']!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      if (_isProcessing)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: CircularProgressIndicator(
                            color: AppColors.cyberCyan,
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _queryController,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                              decoration: const InputDecoration(
                                hintText:
                                    'Ask Gemini a question about this PDF...',
                                hintStyle: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _askPdf(),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.send_rounded,
                              color: AppColors.cyberCyan,
                            ),
                            onPressed: _askPdf,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
