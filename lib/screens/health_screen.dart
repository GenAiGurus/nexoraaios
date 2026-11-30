import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  int _waterIntakeMl = 1750;
  final int _waterGoalMl = 3000;

  void _showAddMedicineDialog() {
    final medController = TextEditingController();
    final dosageController = TextEditingController();
    final timeController = TextEditingController(text: '09:00 AM');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.spaceCardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Add Pill Reminder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: medController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Medicine Name', labelStyle: TextStyle(color: AppColors.emeraldGreen)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dosageController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Dosage (e.g., 1 Tablet 500mg)', labelStyle: TextStyle(color: AppColors.emeraldGreen)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: timeController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Time (e.g., 09:00 AM)', labelStyle: TextStyle(color: AppColors.emeraldGreen)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldGreen),
              onPressed: () async {
                final med = medController.text.trim();
                final user = AuthService.currentUser;
                if (med.isNotEmpty && user != null) {
                  final model = HealthMedicineModel(
                    id: '',
                    medicineName: med,
                    dosage: dosageController.text.trim(),
                    timing: timeController.text.trim(),
                    isTaken: false,
                  );
                  await FirestoreService.saveMedicine(user.uid, model);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add Reminder', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final medicinesAsync = ref.watch(medicinesStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Health & Medicine Companion', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alert_rounded, color: AppColors.emeraldGreen),
            onPressed: _showAddMedicineDialog,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 220,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Summary Row
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.emeraldGreen.withAlpha(120),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.emeraldGreen.withAlpha(30), shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_rounded, color: AppColors.emeraldGreen, size: 36),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Health & Wellness Dashboard', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('Track pill reminders, water intake, sleep quality, and AI symptom advice.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Water & Sleep Widgets Row
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 650) {
                    return Column(
                      children: [
                        _buildWaterTrackerCard(),
                        const SizedBox(height: 16),
                        _buildSleepCard(),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: _buildWaterTrackerCard()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildSleepCard()),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Medicine Reminders Stream Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Medicine Schedule', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: _showAddMedicineDialog,
                    icon: const Icon(Icons.add, color: AppColors.emeraldGreen, size: 18),
                    label: const Text('Add Pill', style: TextStyle(color: AppColors.emeraldGreen, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              medicinesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.emeraldGreen)),
                error: (e, st) => _buildEmptyMedicineState(),
                data: (meds) {
                  if (meds.isEmpty) return _buildEmptyMedicineState();
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: meds.length,
                    itemBuilder: (context, index) {
                      final med = meds[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          borderColor: AppColors.emeraldGreen.withAlpha(100),
                          child: Row(
                            children: [
                              const Icon(Icons.medication_rounded, color: AppColors.emeraldGreen, size: 28),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(med.medicineName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                    const SizedBox(height: 2),
                                    Text('${med.dosage} • ${med.timing}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              Checkbox(
                                value: med.isTaken,
                                activeColor: AppColors.emeraldGreen,
                                onChanged: (val) async {
                                  final user = AuthService.currentUser;
                                  if (user != null) {
                                    final updated = HealthMedicineModel(
                                      id: med.id,
                                      medicineName: med.medicineName,
                                      dosage: med.dosage,
                                      timing: med.timing,
                                      isTaken: val ?? false,
                                    );
                                    await FirestoreService.saveMedicine(user.uid, updated);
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

  Widget _buildWaterTrackerCard() {
    final progress = (_waterIntakeMl / _waterGoalMl).clamp(0.0, 1.0);
    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderColor: Colors.blueAccent.withAlpha(100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_rounded, color: Colors.blueAccent),
              const SizedBox(width: 8),
              const Text('Water Hydration Tracker', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              const Spacer(),
              Text('$_waterIntakeMl / $_waterGoalMl ml', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress, backgroundColor: Colors.white12, color: Colors.blueAccent),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              onPressed: () => setState(() => _waterIntakeMl = (_waterIntakeMl + 250).clamp(0, _waterGoalMl)),
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              label: const Text('+250 ml', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepCard() {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.softPink.withAlpha(100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(Icons.bedtime_rounded, color: AppColors.softPink),
              SizedBox(width: 8),
              Text('Sleep Tracker', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              Spacer(),
              Text('7.5 hrs (Optimal)', style: TextStyle(color: AppColors.softPink, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          SizedBox(height: 10),
          Text('Deep Sleep: 2.2 hrs • REM: 1.8 hrs • Quality Score: 92%', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEmptyMedicineState() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.emeraldGreen.withAlpha(80),
      child: Column(
        children: [
          const Icon(Icons.medication_outlined, size: 48, color: AppColors.emeraldGreen),
          const SizedBox(height: 10),
          const Text('No Medicine Reminders Yet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Add your daily prescriptions for automated dosage alerts.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldGreen),
            onPressed: _showAddMedicineDialog,
            child: const Text('Add First Pill', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
