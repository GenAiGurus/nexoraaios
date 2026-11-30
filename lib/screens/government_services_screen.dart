import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

class GovernmentServicesScreen extends ConsumerWidget {
  const GovernmentServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final govDocsAsync = ref.watch(governmentDocsStreamProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Government Services & Vault', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: LivingUniverseBackground(
        starCount: 200,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Indian Government Services & Vault', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Aadhaar, PAN, Passport, Driving Licence, Voter ID, Government Schemes, & Renewal Reminders.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),

              // Digital Document Vault Grid
              const Text('Digital Document Cards', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 3,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isMobile ? 2.2 : 1.6,
                ),
                children: [
                  _buildGovCard('Aadhaar Card', 'XXXX-XXXX-9901', 'Verified & Synced', AppColors.cyberCyan),
                  _buildGovCard('PAN Card', 'ABCDE1234F', 'Active Status', AppColors.stellarAmber),
                  _buildGovCard('Passport', 'Z9910293', 'Expires 2032', AppColors.softPink),
                  _buildGovCard('Driving Licence', 'DL-14202100099', 'Active (2 Wheeler/4 Wheeler)', AppColors.emeraldGreen),
                  _buildGovCard('Voter ID', 'EPIC982104', 'Registered Ward 4', Colors.blueAccent),
                  _buildGovCard('Government Schemes', 'Welfare & Scholarships', '3 Eligible Programs', Colors.purpleAccent),
                ],
              ),
              const SizedBox(height: 24),

              // Firestore Vault Documents Stream
              const Text('Secure Encrypted Vault Stream', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              govDocsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.cyberCyan)),
                error: (e, st) => _buildEmptyVaultState(),
                data: (docs) {
                  if (docs.isEmpty) return _buildEmptyVaultState();
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          borderColor: AppColors.glassBorderCyan,
                          child: Row(
                            children: [
                              const Icon(Icons.security_rounded, color: AppColors.cyberCyan),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(doc.docType, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                    Text('No: ${doc.docNumber} • Holder: ${doc.holderName}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGovCard(String title, String subtitle, String status, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: color.withAlpha(100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              Icon(Icons.verified_user_rounded, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'monospace')),
          const Spacer(),
          Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptyVaultState() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderColor: AppColors.glassBorderCyan,
      child: const Center(
        child: Text('No additional custom documents in vault.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
      ),
    );
  }
}
