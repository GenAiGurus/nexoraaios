import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';
import '../widgets/universe/mascot_sitting_pair.dart';
import '../widgets/universe/nexora_brand_header.dart';

/// Phase 3 - Flagship Welcome Landing Screen
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _isLoading = false;

  void _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final cred = await AuthService.signInWithGoogle();
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (cred != null && cred.user != null) {
        final isComplete = await FirestoreService.isProfileComplete(cred.user!.uid);
        if (!mounted) return;

        if (isComplete) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-In failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _handleAppleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final cred = await AuthService.signInWithApple();
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (cred != null && cred.user != null) {
        final isComplete = await FirestoreService.isProfileComplete(cred.user!.uid);
        if (!mounted) return;

        if (isComplete) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Apple Sign-In failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 650;

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      body: LivingUniverseBackground(
        starCount: 300,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20.0 : 36.0,
                vertical: 24.0,
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Brand Logo & Glowing Header
                    const NexoraBrandHeader(
                      logoSize: 140,
                    ),
                    const SizedBox(height: 8),

                    // Mascots Sitting Assembly + Glass Card
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Nova & Pinky Sitting Pair Welcoming User
                        const Positioned(
                          top: -65,
                          left: 20,
                          right: 20,
                          child: MascotSittingPairWidget(
                            botSize: 100,
                          ),
                        ),

                        // Apple VisionOS Floating Glass Card
                        Container(
                          margin: const EdgeInsets.only(top: 40),
                          child: GlassCard(
                            borderRadius: 28,
                            padding: const EdgeInsets.all(28),
                            borderColor: AppColors.glassBorderWhite,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 12),
                                // Subtitle Greeting
                                Text(
                                  'Your AI Life Companion',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isMobile ? 20 : 24,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Empowering your daily productivity, learning, health, finance, and creativity across every stage of life.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 28),

                                if (_isLoading) ...[
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(24.0),
                                      child: CircularProgressIndicator(
                                        color: AppColors.cyberCyan,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ] else ...[
                                  // Action Buttons
                                  // 0. Guest Demo Mode (Instant Emergency Entry)
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.cyberCyan, AppColors.neonPurple],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: AppColors.cyanGlow,
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                                        },
                                        borderRadius: BorderRadius.circular(16),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                          child: Row(
                                            children: [
                                              Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 24),
                                              SizedBox(width: 14),
                                              Expanded(
                                                child: Text(
                                                  'Guest Demo Mode (Instant Access)',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                color: Colors.white,
                                                size: 14,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // 1. Continue with Google
                                  _buildAuthOptionButton(
                                    context: context,
                                    icon: Icons.g_mobiledata_rounded,
                                    iconColor: Colors.redAccent,
                                    label: 'Continue with Google',
                                    onPressed: _handleGoogleSignIn,
                                  ),
                                  const SizedBox(height: 12),

                                  // 2. Continue with Apple
                                  _buildAuthOptionButton(
                                    context: context,
                                    icon: Icons.apple,
                                    iconColor: Colors.white,
                                    label: 'Continue with Apple',
                                    onPressed: _handleAppleSignIn,
                                  ),
                                  const SizedBox(height: 12),

                                  // 3. Continue with Phone Number
                                  _buildAuthOptionButton(
                                    context: context,
                                    icon: Icons.phone_android_rounded,
                                    iconColor: AppColors.cyberCyan,
                                    label: 'Continue with Phone Number',
                                    onPressed: () {
                                      Navigator.pushNamed(context, AppRoutes.otp);
                                    },
                                  ),
                                  const SizedBox(height: 12),

                                  // 4. Continue with Email
                                  _buildAuthOptionButton(
                                    context: context,
                                    icon: Icons.email_rounded,
                                    iconColor: const Color(0xFFFFB7D5),
                                    label: 'Continue with Email',
                                    onPressed: () {
                                      Navigator.pushNamed(context, AppRoutes.login);
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Divider
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: Colors.white.withAlpha(40),
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        'OR',
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: Colors.white.withAlpha(40),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Sign In & Create Account Row
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          Navigator.pushNamed(context, AppRoutes.login);
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: BorderSide(
                                            color: AppColors.cyberCyan.withAlpha(140),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: const Text(
                                          'Sign In',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pushNamed(context, AppRoutes.register);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.cyberCyan,
                                          foregroundColor: AppColors.spaceDarkBg,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          elevation: 4,
                                          shadowColor: AppColors.cyberCyan.withAlpha(150),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: const Text(
                                          'Create Account',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildAuthOptionButton({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withAlpha(25),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
