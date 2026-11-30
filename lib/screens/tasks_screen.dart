import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    String selectedBot = 'Nova';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.spaceCardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Create New Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  labelStyle: TextStyle(color: AppColors.cyberCyan),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedBot,
                dropdownColor: AppColors.spaceDarkBg,
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'Nova', child: Text('Assigned: Nova (Blue)')),
                  DropdownMenuItem(value: 'Pinky', child: Text('Assigned: Pinky (Pink)')),
                ],
                onChanged: (val) => selectedBot = val ?? 'Nova',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
              onPressed: () async {
                final title = titleController.text.trim();
                final user = AuthService.currentUser;
                if (title.isNotEmpty && user != null) {
                  final task = ProjectTaskModel(
                    id: '',
                    projectId: 'default',
                    title: title,
                    status: 'To Do',
                    assignedBot: selectedBot,
                  );
                  await FirestoreService.saveTask(user.uid, task);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add Task', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksStreamProvider);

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
          'Tasks & Kanban Board',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.cyberCyan),
            onPressed: _showAddTaskDialog,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Workspace Task Board',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddTaskDialog,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
                    icon: const Icon(Icons.add, color: Colors.black),
                    label: const Text('New Task', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: tasksAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.cyberCyan)),
                  error: (e, st) => _buildEmptyState(),
                  data: (tasks) {
                    if (tasks.isEmpty) return _buildEmptyState();
                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderColor: task.assignedBot == 'Nova' ? AppColors.glassBorderCyan : AppColors.glassBorderPink,
                            child: Row(
                              children: [
                                Icon(
                                  task.assignedBot == 'Nova' ? Icons.smart_toy_rounded : Icons.face_rounded,
                                  color: task.assignedBot == 'Nova' ? AppColors.cyberCyan : AppColors.softPink,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task.title,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Assigned: ${task.assignedBot} • Status: ${task.status}',
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.cyberCyan.withAlpha(40),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    task.status,
                                    style: const TextStyle(color: AppColors.cyberCyan, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        borderColor: AppColors.glassBorderCyan,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt_rounded, size: 64, color: AppColors.cyberCyan),
            const SizedBox(height: 16),
            const Text(
              'No Tasks Found',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your task board is empty. Click below to add a new task.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
              onPressed: _showAddTaskDialog,
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text('Create Task', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
