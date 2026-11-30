import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nexora_models.dart';
import '../providers/app_providers.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class TravelScreen extends ConsumerStatefulWidget {
  const TravelScreen({super.key});

  @override
  ConsumerState<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends ConsumerState<TravelScreen> {
  void _showAddTripDialog() {
    final destController = TextEditingController();
    final budgetController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.spaceCardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Plan New Trip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: destController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Destination (e.g., Tokyo, Japan)', labelStyle: TextStyle(color: AppColors.cyberCyan)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: budgetController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Travel Budget (\$) ', labelStyle: TextStyle(color: AppColors.cyberCyan)),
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
                final dest = destController.text.trim();
                final budget = double.tryParse(budgetController.text.trim()) ?? 0.0;
                final user = AuthService.currentUser;
                if (dest.isNotEmpty && user != null) {
                  final trip = TravelTripModel(
                    id: '',
                    destination: dest,
                    startDate: '2026-09-01',
                    endDate: '2026-09-10',
                    budget: budget,
                  );
                  await FirestoreService.saveTrip(user.uid, trip);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Save Trip', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tripsAsync = ref.watch(travelTripsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Travel & Itinerary Companion', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_rounded, color: AppColors.cyberCyan),
            onPressed: _showAddTripDialog,
          ),
        ],
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Upcoming Trips & Itineraries', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
                    onPressed: _showAddTripDialog,
                    icon: const Icon(Icons.flight_takeoff_rounded, color: Colors.black),
                    label: const Text('Plan Trip', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Expanded(
                child: tripsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.cyberCyan)),
                  error: (e, st) => _buildEmptyTripState(),
                  data: (trips) {
                    if (trips.isEmpty) return _buildEmptyTripState();
                    return ListView.builder(
                      itemCount: trips.length,
                      itemBuilder: (context, index) {
                        final trip = trips[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            padding: const EdgeInsets.all(18),
                            borderColor: AppColors.glassBorderCyan,
                            child: Row(
                              children: [
                                const Icon(Icons.flight_land_rounded, color: AppColors.cyberCyan, size: 32),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(trip.destination, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text('Dates: ${trip.startDate} to ${trip.endDate} • Budget: \$${trip.budget.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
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

  Widget _buildEmptyTripState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(32),
        borderColor: AppColors.glassBorderCyan,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flight_takeoff_outlined, size: 64, color: AppColors.cyberCyan),
            const SizedBox(height: 16),
            const Text('No Trips Planned Yet', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Plan your next trip itinerary, packing list, and travel budget.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
              onPressed: _showAddTripDialog,
              child: const Text('Plan Your First Trip', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
