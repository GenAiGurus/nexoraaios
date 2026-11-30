import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  final Map<String, List<Map<String, String>>> _kanbanColumns = {
    'To Do': [
      {'title': 'Implement Firebase Auth Integration', 'tag': 'Backend', 'bot': 'Nova'},
      {'title': 'Design Glassmorphic Settings Modal', 'tag': 'UI/UX', 'bot': 'Pinky'},
    ],
    'In Progress': [
      {'title': 'NEXORA App Store Release Build', 'tag': 'DevOps', 'bot': 'Nova'},
      {'title': 'AI Voice Assistant Waveform Tuning', 'tag': 'AI Core', 'bot': 'Nova'},
    ],
    'Review': [
      {'title': 'Mascot Animation State Loops', 'tag': 'Animation', 'bot': 'Pinky'},
    ],
    'Done': [
      {'title': 'Splash Screen Cosmic Zoom', 'tag': 'UI/UX', 'bot': 'Pinky'},
      {'title': 'Riverpod MVVM Architecture Setup', 'tag': 'Core', 'bot': 'Nova'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Workspace Kanban Board',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cyberCyan,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New Task', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Kanban Columns Grid
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _kanbanColumns.entries.map((entry) {
                  return Container(
                    width: 280,
                    margin: const EdgeInsets.only(right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Column Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.glassWhite15,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Row(
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.cyberCyan.withAlpha(40),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${entry.value.length}',
                                  style: const TextStyle(color: AppColors.cyberCyan, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Cards List
                        Expanded(
                          child: ListView.builder(
                            itemCount: entry.value.length,
                            itemBuilder: (context, idx) {
                              final task = entry.value[idx];
                              final isNova = task['bot'] == 'Nova';

                              return GlassCard(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                borderColor: isNova ? AppColors.glassBorderCyan : AppColors.glassBorderPink,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task['title']!,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.glassWhite10,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            task['tag']!,
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                                          ),
                                        ),
                                        const Spacer(),
                                        Icon(
                                          isNova ? Icons.smart_toy_rounded : Icons.auto_awesome_rounded,
                                          color: isNova ? AppColors.cyberCyan : AppColors.softPink,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
