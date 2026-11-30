import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  void _showAddShoppingItemDialog() {
    final itemController = TextEditingController();
    final qtyController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.spaceCardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Add Family Shopping Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Item Name', labelStyle: TextStyle(color: AppColors.softPink)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Quantity / Note', labelStyle: TextStyle(color: AppColors.softPink)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.softPink),
              onPressed: () async {
                final item = itemController.text.trim();
                final user = AuthService.currentUser;
                if (item.isNotEmpty && user != null) {
                  final model = FamilyShoppingItemModel(
                    id: '',
                    itemName: item,
                    quantity: qtyController.text.trim(),
                    isCompleted: false,
                  );
                  await FirestoreService.saveShoppingItem(user.uid, model);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shoppingAsync = ref.watch(shoppingStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Family Hub & Shared Space', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart_rounded, color: AppColors.softPink),
            onPressed: _showAddShoppingItemDialog,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Shared Family Hub', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Shared calendar, family notes, shopping lists, and emergency contacts.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              // Emergency Quick Dial Contacts Card
              GlassCard(
                padding: const EdgeInsets.all(18),
                borderColor: Colors.redAccent.withAlpha(120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.phone_in_talk_rounded, color: Colors.redAccent),
                        SizedBox(width: 8),
                        Text('Emergency Family Contacts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildContactChip('Mom', 'Primary Emergency'),
                        _buildContactChip('Dad', 'Secondary Contact'),
                        _buildContactChip('Doctor', 'Family Clinic'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Shared Shopping List Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Shared Grocery & Shopping List', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.softPink),
                    onPressed: _showAddShoppingItemDialog,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              shoppingAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.softPink)),
                error: (e, st) => _buildEmptyShoppingState(),
                data: (items) {
                  if (items.isEmpty) return _buildEmptyShoppingState();
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: AppColors.softPink.withAlpha(100),
                          child: Row(
                            children: [
                              const Icon(Icons.shopping_bag_outlined, color: AppColors.softPink),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${item.itemName} (${item.quantity})',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                              Checkbox(
                                value: item.isCompleted,
                                activeColor: AppColors.softPink,
                                onChanged: (val) async {
                                  final user = AuthService.currentUser;
                                  if (user != null) {
                                    final updated = FamilyShoppingItemModel(
                                      id: item.id,
                                      itemName: item.itemName,
                                      quantity: item.quantity,
                                      isCompleted: val ?? false,
                                    );
                                    await FirestoreService.saveShoppingItem(user.uid, updated);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactChip(String name, String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.redAccent.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withAlpha(80)),
      ),
      child: Column(
        children: [
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(role, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildEmptyShoppingState() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.softPink.withAlpha(80),
      child: Column(
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 48, color: AppColors.softPink),
          const SizedBox(height: 10),
          const Text('Shopping List Empty', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Add groceries and household items for the family.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.softPink),
            onPressed: _showAddShoppingItemDialog,
            child: const Text('Add Shopping Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
