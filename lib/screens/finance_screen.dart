import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  void _showAddTransactionDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedType = 'Expense';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.spaceCardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Add Financial Transaction', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Title / Item', labelStyle: TextStyle(color: AppColors.stellarAmber)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Amount (\$ or ₹)', labelStyle: TextStyle(color: AppColors.stellarAmber)),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedType,
                dropdownColor: AppColors.spaceDarkBg,
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'Expense', child: Text('Expense')),
                  DropdownMenuItem(value: 'Income', child: Text('Income')),
                ],
                onChanged: (val) => selectedType = val ?? 'Expense',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.stellarAmber),
              onPressed: () async {
                final title = titleController.text.trim();
                final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                final user = AuthService.currentUser;
                if (title.isNotEmpty && user != null) {
                  final record = FinanceRecordModel(
                    id: '',
                    title: title,
                    amount: amt,
                    type: selectedType,
                    category: 'General',
                    date: DateTime.now(),
                  );
                  await FirestoreService.saveFinanceRecord(user.uid, record);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Save Record', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeAsync = ref.watch(financeStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Finance & Tax Advisor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.stellarAmber),
            onPressed: _showAddTransactionDialog,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Header
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.stellarAmber,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Net Financial Balance', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        SizedBox(height: 4),
                        Text('\$14,280.50', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.stellarAmber),
                      onPressed: _showAddTransactionDialog,
                      icon: const Icon(Icons.add, color: Colors.black),
                      label: const Text('Add Transaction', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text('Transactions Stream', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Expanded(
                child: financeAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.stellarAmber)),
                  error: (e, st) => _buildEmptyFinanceState(),
                  data: (records) {
                    if (records.isEmpty) return _buildEmptyFinanceState();
                    return ListView.builder(
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final rec = records[index];
                        final isExpense = rec.type == 'Expense';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderColor: isExpense ? Colors.redAccent.withAlpha(80) : AppColors.emeraldGreen.withAlpha(80),
                            child: Row(
                              children: [
                                Icon(
                                  isExpense ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                  color: isExpense ? Colors.redAccent : AppColors.emeraldGreen,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(rec.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                      Text('${rec.category} • ${rec.date.day}/${rec.date.month}/${rec.date.year}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${isExpense ? '-' : '+'}\$${rec.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: isExpense ? Colors.redAccent : AppColors.emeraldGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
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

  Widget _buildEmptyFinanceState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        borderColor: AppColors.stellarAmber.withAlpha(100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 64, color: AppColors.stellarAmber),
            const SizedBox(height: 16),
            const Text('No Transactions Logged', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Your financial ledger is empty. Log income and expenses to track budget goals.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.stellarAmber),
              onPressed: _showAddTransactionDialog,
              child: const Text('Add First Transaction', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
