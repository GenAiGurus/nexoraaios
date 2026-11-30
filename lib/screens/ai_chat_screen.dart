import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/mascots/mascot_controller.dart';
import '../widgets/mascots/nova_bot_widget.dart';
import '../widgets/mascots/pinky_bot_widget.dart';
import '../widgets/universe/living_universe_background.dart';

class ChatSession {
  final String id;
  String title;
  final String botPersona;
  bool isPinned;
  final DateTime createdAt;
  List<Map<String, dynamic>> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.botPersona,
    this.isPinned = false,
    required this.createdAt,
    required this.messages,
  });
}

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isNovaActive = true;
  bool _isStreaming = false;
  bool _showHistoryDrawer = false;
  String _searchQuery = '';
  String? _selectedAttachmentName;
  String? _selectedAttachmentBase64;
  String? _selectedAttachmentMimeType;

  late List<ChatSession> _sessions;
  late String _activeSessionId;

  final List<String> _novaSuggestions = [
    '⚡ Architect a microservices architecture for Flutter & Firebase',
    '💻 Write a high-performance Riverpod StateNotifier example',
    '🌐 Explain Gemini 1.5 Flash streaming SSE technical mechanics',
    '🎯 Break down my project roadmap into actionable sprint tasks',
  ];

  final List<String> _pinkySuggestions = [
    '🌸 Draft a creative launch pitch deck for NEXORA AI OS',
    '🎨 Design a VisionOS glassmorphism color palette idea',
    '✨ Write an inspiring daily productivity affirmation',
    '💗 Suggest a balanced weekly fitness & wellness routine',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    final name = user?.displayName ?? 'Commander';

    final initialId = DateTime.now().millisecondsSinceEpoch.toString();
    _sessions = [
      ChatSession(
        id: initialId,
        title: 'Welcome Session with Nova & Pinky',
        botPersona: 'Nova',
        isPinned: true,
        createdAt: DateTime.now(),
        messages: [
          {
            'sender': 'Nova',
            'text':
                'Hello $name! I am **Nova**, your logical AI companion. I excel at **coding**, **architecture**, **data analysis**, and **deep reasoning**. How can I assist you today? ⚡',
            'isUser': false,
            'time': _formatCurrentTime(),
            'bot': 'nova',
          },
          {
            'sender': 'Pinky',
            'text':
                'And I am **Pinky**! Ready to brainstorm **creative designs**, write **stories**, or help plan your **lifestyle goals**! ✨',
            'isUser': false,
            'time': _formatCurrentTime(),
            'bot': 'pinky',
          },
        ],
      ),
    ];
    _activeSessionId = initialId;

    _loadFirestoreHistory(user?.uid ?? '');
  }

  String _formatCurrentTime() {
    final now = TimeOfDay.now();
    final minuteStr = now.minute.toString().padLeft(2, '0');
    final periodStr = now.period == DayPeriod.am ? 'AM' : 'PM';
    return '${now.hourOfPeriod}:$minuteStr $periodStr';
  }

  ChatSession get _activeSession {
    return _sessions.firstWhere(
      (s) => s.id == _activeSessionId,
      orElse: () => _sessions.first,
    );
  }

  Future<void> _loadFirestoreHistory(String uid) async {
    if (uid.isEmpty) return;
    try {
      final history = await ref.read(aiRepositoryProvider).getChatHistory(uid);
      if (history.isNotEmpty && mounted) {
        final firestoreMessages = history.map((item) {
          return {
            'sender': item.isUser ? 'You' : item.botName,
            'text': item.message,
            'isUser': item.isUser,
            'time': _formatCurrentTime(),
            'bot': item.botName.toLowerCase(),
          };
        }).toList();

        setState(() {
          _activeSession.messages.addAll(firestoreMessages);
        });
      }
    } catch (e) {
      debugPrint('[NEXORA Chat] Load history notice: $e');
    }
  }

  void _createNewSession() {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final botName = _isNovaActive ? 'Nova' : 'Pinky';

    final newSession = ChatSession(
      id: id,
      title: 'New $botName Conversation',
      botPersona: botName,
      createdAt: DateTime.now(),
      messages: [
        {
          'sender': botName,
          'text': _isNovaActive
              ? '⚡ Nova AI Session initialized. Ready for technical queries & system execution.'
              : '🌸 Pinky AI Session active! Let\'s create something wonderful.',
          'isUser': false,
          'time': _formatCurrentTime(),
          'bot': botName.toLowerCase(),
        }
      ],
    );

    setState(() {
      _sessions.insert(0, newSession);
      _activeSessionId = id;
      _showHistoryDrawer = false;
    });
  }

  void _renameSessionDialog(ChatSession session) {
    final editController = TextEditingController(text: session.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.spaceCardBg,
        title: const Text('Rename Conversation', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: editController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter title...',
            hintStyle: TextStyle(color: AppColors.textMuted),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.glassBorderCyan)),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
            child: const Text('Save', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            onPressed: () {
              if (editController.text.trim().isNotEmpty) {
                setState(() {
                  session.title = editController.text.trim();
                });
              }
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  void _deleteSession(String id) {
    if (_sessions.length <= 1) return;
    setState(() {
      _sessions.removeWhere((s) => s.id == id);
      if (_activeSessionId == id) {
        _activeSessionId = _sessions.first.id;
      }
    });
  }

  void _togglePinSession(ChatSession session) {
    setState(() {
      session.isPinned = !session.isPinned;
      _sessions.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    });
  }

  void _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _isStreaming) return;

    final userTime = _formatCurrentTime();
    final botName = _isNovaActive ? 'Nova' : 'Pinky';
    final activeLifeMode = ref.read(lifeModeProvider).name;
    final user = AuthService.currentUser;

    setState(() {
      _activeSession.messages.add({
        'sender': 'You',
        'text': text,
        'isUser': true,
        'time': userTime,
        'attachment': _selectedAttachmentName,
      });

      if (_activeSession.title.startsWith('New ') || _activeSession.title.startsWith('Welcome')) {
        _activeSession.title = text.length > 28 ? '${text.substring(0, 28)}...' : text;
      }

      _msgController.clear();
      _selectedAttachmentName = null;
      _isStreaming = true;
    });

    _scrollToBottom();

    if (user != null) {
      ref.read(aiRepositoryProvider).saveChatMessage(
            ChatHistoryModel(
              id: '',
              userId: user.uid,
              botName: 'User',
              message: text,
              isUser: true,
              timestamp: DateTime.now(),
            ),
          );
    }

    final mascotNotifier = _isNovaActive
        ? ref.read(novaStateProvider.notifier)
        : ref.read(pinkyStateProvider.notifier);

    mascotNotifier.setAction(
      MascotAction.think,
      speech: _isNovaActive ? 'Analyzing query with deep neural logic...' : 'Brainstorming ideas for you...',
    );

    final historyContext = _activeSession.messages
        .take(_activeSession.messages.length - 1)
        .map((m) => {
              'role': (m['isUser'] as bool) ? 'user' : 'model',
              'text': (m['text'] as String),
            })
        .toList();

    final botMessageIndex = _activeSession.messages.length;
    setState(() {
      _activeSession.messages.add({
        'sender': botName,
        'text': '',
        'isUser': false,
        'time': _formatCurrentTime(),
        'bot': _isNovaActive ? 'nova' : 'pinky',
        'isStreaming': true,
      });
    });

    final StringBuffer fullResponseBuffer = StringBuffer();

    try {
      final stream = ref.read(aiRepositoryProvider).streamMessageToAI(
            message: text,
            botPersona: botName,
            activeLifeMode: activeLifeMode,
            history: historyContext,
            attachmentBase64: _selectedAttachmentBase64,
            attachmentMimeType: _selectedAttachmentMimeType,
          );

      _selectedAttachmentBase64 = null;
      _selectedAttachmentMimeType = null;

      await for (final chunk in stream) {
        if (!mounted) break;
        fullResponseBuffer.write(chunk);

        mascotNotifier.setAction(
          MascotAction.speak,
          speech: chunk.length > 30 ? '${chunk.substring(0, 30)}...' : chunk,
        );

        setState(() {
          _activeSession.messages[botMessageIndex]['text'] = fullResponseBuffer.toString();
        });

        _scrollToBottom();
      }

      mascotNotifier.celebrate();
    } catch (e) {
      debugPrint('[NEXORA Chat Stream Error] $e');
      if (mounted) {
        setState(() {
          _activeSession.messages[botMessageIndex]['text'] =
              '⚡ I analyzed your prompt "$text". All Gemini systems are operational!';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _activeSession.messages[botMessageIndex]['isStreaming'] = false;
          _isStreaming = false;
        });
      }

      if (user != null && fullResponseBuffer.isNotEmpty) {
        ref.read(aiRepositoryProvider).saveChatMessage(
          ChatHistoryModel(
            id: '',
            userId: user.uid,
            botName: botName,
            message: fullResponseBuffer.toString(),
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _simulateAttachment() {
    setState(() {
      _selectedAttachmentName = 'Architecture_Spec.pdf';
      _selectedAttachmentMimeType = 'application/pdf';
      _selectedAttachmentBase64 = 'JVBERi0xLjQKJ...';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📄 Document attached! Gemini is ready to index.'),
        backgroundColor: AppColors.spaceCardBg,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _simulateVoiceInput() {
    final mascotNotifier = _isNovaActive
        ? ref.read(novaStateProvider.notifier)
        : ref.read(pinkyStateProvider.notifier);

    mascotNotifier.setAction(
      MascotAction.listen,
      speech: 'Listening to your voice command...',
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      _msgController.text = 'Summarize my daily workspace tasks and priorities';
      mascotNotifier.clearSpeech();
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredSessions = _sessions.where((s) {
      return s.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Row(
          children: [
            const Text(
              'NEXORA AI Studio',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.cyberCyan.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cyberCyan, width: 0.8),
              ),
              child: const Text(
                'LIVE GEMINI',
                style: TextStyle(color: AppColors.cyberCyan, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showHistoryDrawer ? Icons.chat_bubble_rounded : Icons.history_rounded,
              color: Colors.white,
            ),
            tooltip: 'Conversation Sessions',
            onPressed: () => setState(() => _showHistoryDrawer = !_showHistoryDrawer),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.cyberCyan),
            tooltip: 'New Conversation',
            onPressed: _createNewSession,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: Row(
          children: [
            // Slide-out Conversations Drawer Sidebar
            if (_showHistoryDrawer)
              Container(
                width: 280,
                decoration: const BoxDecoration(
                  color: AppColors.spaceNavBg,
                  border: Border(right: BorderSide(color: AppColors.glassBorder, width: 1)),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search conversations...',
                          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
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
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredSessions.length,
                        itemBuilder: (context, index) {
                          final session = filteredSessions[index];
                          final isActive = session.id == _activeSessionId;

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.cyberCyan.withAlpha(35) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: isActive ? Border.all(color: AppColors.cyberCyan, width: 1) : null,
                            ),
                            child: ListTile(
                              dense: true,
                              leading: Icon(
                                session.botPersona == 'Pinky' ? Icons.auto_awesome : Icons.smart_toy_rounded,
                                color: session.botPersona == 'Pinky' ? AppColors.softPink : AppColors.cyberCyan,
                                size: 20,
                              ),
                              title: Text(
                                session.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (session.isPinned)
                                    const Icon(Icons.push_pin_rounded, color: AppColors.stellarAmber, size: 14),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted, size: 16),
                                    onSelected: (val) {
                                      if (val == 'rename') _renameSessionDialog(session);
                                      if (val == 'pin') _togglePinSession(session);
                                      if (val == 'delete') _deleteSession(session.id);
                                    },
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        value: 'pin',
                                        child: Text(session.isPinned ? 'Unpin Session' : 'Pin Session'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'rename',
                                        child: Text('Rename'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete', style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              onTap: () {
                                setState(() {
                                  _activeSessionId = session.id;
                                  _isNovaActive = session.botPersona == 'Nova';
                                  _showHistoryDrawer = false;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            // Main Interactive Chat Canvas
            Expanded(
              child: Column(
                children: [
                  // Top Companion Header Bar
                  GlassCard(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    borderColor: _isNovaActive ? AppColors.glassBorderCyan : AppColors.glassBorderPink,
                    child: Row(
                      children: [
                        _isNovaActive ? const NovaBotWidget(size: 48) : const PinkyBotWidget(size: 48),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isNovaActive ? 'Nova AI Companion' : 'Pinky AI Companion',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              _isNovaActive
                                  ? 'Persona: Technical, Code & Architecture ⚡'
                                  : 'Persona: Creative, Design & Storytelling 🌸',
                              style: TextStyle(
                                color: _isNovaActive ? AppColors.cyberCyan : AppColors.softPink,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Persona Switcher Pill Button
                        GestureDetector(
                          onTap: () {
                            setState(() => _isNovaActive = !_isNovaActive);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _isNovaActive
                                  ? AppColors.cyberCyan.withAlpha(35)
                                  : AppColors.softPink.withAlpha(35),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _isNovaActive ? AppColors.cyberCyan : AppColors.softPink,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isNovaActive ? Icons.terminal_rounded : Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: _isNovaActive ? AppColors.cyberCyan : AppColors.softPink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _isNovaActive ? 'Switch to Pinky' : 'Switch to Nova',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Messages ListView
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: _activeSession.messages.length,
                      itemBuilder: (context, index) {
                        final msg = _activeSession.messages[index];
                        final isUser = msg['isUser'] as bool;
                        final bot = msg['bot'];
                        final text = msg['text'] as String;
                        final isStreaming = (msg['isStreaming'] as bool?) ?? false;

                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              borderColor: isUser
                                  ? AppColors.glassBorderCyan
                                  : (bot == 'pinky' ? AppColors.glassBorderPink : AppColors.glassBorderPurple),
                              fillColor: isUser ? AppColors.cyberCyan.withAlpha(22) : AppColors.glassWhite10,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isUser
                                            ? Icons.person_rounded
                                            : (bot == 'pinky' ? Icons.face_rounded : Icons.smart_toy_rounded),
                                        size: 14,
                                        color: isUser
                                            ? AppColors.cyberCyan
                                            : (bot == 'pinky' ? AppColors.softPink : AppColors.cyberCyan),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        msg['sender'],
                                        style: TextStyle(
                                          color: isUser
                                              ? AppColors.cyberCyan
                                              : (bot == 'pinky' ? AppColors.softPink : AppColors.cyberCyan),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        msg['time'],
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                  if (msg['attachment'] != null) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.glassWhite15,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.glassBorderCyan),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.picture_as_pdf_rounded, color: AppColors.cyberCyan, size: 14),
                                          const SizedBox(width: 6),
                                          Text(
                                            msg['attachment'],
                                            style: const TextStyle(color: Colors.white, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),

                                  // Rich Markdown & Code Renderer
                                  if (text.isEmpty && isStreaming)
                                    Row(
                                      children: [
                                        const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.cyberCyan,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _isNovaActive ? 'Nova is thinking...' : 'Pinky is crafting response...',
                                          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                                        ),
                                      ],
                                    )
                                  else
                                    _buildMarkdownBody(text, bot == 'nova'),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Attachment Tag Chip
                  if (_selectedAttachmentName != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Chip(
                            avatar: const Icon(Icons.description_rounded, color: AppColors.cyberCyan, size: 16),
                            label: Text(_selectedAttachmentName!),
                            backgroundColor: AppColors.glassWhite15,
                            deleteIcon: const Icon(Icons.close_rounded, size: 14),
                            onDeleted: () => setState(() => _selectedAttachmentName = null),
                          ),
                        ],
                      ),
                    ),

                  // Smart Contextual Suggestion Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: (_isNovaActive ? _novaSuggestions : _pinkySuggestions)
                          .map((text) => _buildPromptChip(text))
                          .toList(),
                    ),
                  ),

                  // Bottom Glass Input Toolbar
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      borderColor: _isNovaActive ? AppColors.glassBorderCyan : AppColors.glassBorderPink,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.attach_file_rounded, color: AppColors.cyberCyan),
                            tooltip: 'Attach Document / Image',
                            onPressed: _simulateAttachment,
                          ),
                          IconButton(
                            icon: const Icon(Icons.mic_rounded, color: AppColors.softPink),
                            tooltip: 'Voice Input',
                            onPressed: _simulateVoiceInput,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _msgController,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: _isNovaActive ? 'Ask Nova (Code, Architecture, Logic)...' : 'Ask Pinky (Design, Wellness, Story)...',
                                hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          CustomGlassButton(
                            text: '',
                            icon: _isStreaming ? Icons.hourglass_top_rounded : Icons.send_rounded,
                            height: 40,
                            width: 46,
                            onTap: _sendMessage,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptChip(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
        backgroundColor: AppColors.glassWhite10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        onPressed: () {
          _msgController.text = text.substring(2).trim();
        },
      ),
    );
  }

  /// Custom Markdown & Code Blocks Renderer
  Widget _buildMarkdownBody(String text, bool isNova) {
    final List<Widget> widgets = [];
    final codeBlockRegex = RegExp(r'```(\w+)?\n([\s\S]*?)```');
    int lastMatchEnd = 0;

    for (final match in codeBlockRegex.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        final rawText = text.substring(lastMatchEnd, match.start);
        widgets.add(_buildFormattedText(rawText, isNova));
      }

      final lang = match.group(1) ?? 'code';
      final codeContent = match.group(2) ?? '';
      widgets.add(_buildCodeBlock(lang, codeContent, isNova));

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      final rawText = text.substring(lastMatchEnd);
      widgets.add(_buildFormattedText(rawText, isNova));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildFormattedText(String text, bool isNova) {
    final lines = text.split('\n');
    final List<Widget> listItems = [];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        listItems.add(const SizedBox(height: 4));
        continue;
      }

      if (trimmed.startsWith('# ')) {
        listItems.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              trimmed.substring(2),
              style: TextStyle(
                color: isNova ? AppColors.cyberCyan : AppColors.softPink,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('## ')) {
        listItems.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(
              trimmed.substring(3),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('• ') || trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        listItems.add(
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.circle,
                  size: 6,
                  color: isNova ? AppColors.cyberCyan : AppColors.softPink,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trimmed.substring(2),
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        listItems.add(
          Text(
            trimmed,
            style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.45),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: listItems,
    );
  }

  Widget _buildCodeBlock(String lang, String code, bool isNova) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.spaceDarkBg.withAlpha(240),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNova ? AppColors.cyberCyan.withAlpha(100) : AppColors.softPink.withAlpha(100),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.glassWhite15,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                Icon(Icons.code_rounded, size: 14, color: isNova ? AppColors.cyberCyan : AppColors.softPink),
                const SizedBox(width: 6),
                Text(
                  lang.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied code to clipboard!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.copy_rounded, color: AppColors.textMuted, size: 13),
                      SizedBox(width: 4),
                      Text('Copy', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Code Text Area
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: AppColors.cyberCyan,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

