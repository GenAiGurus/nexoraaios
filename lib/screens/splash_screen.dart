import 'dart:async';
import 'package:flutter/material.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/universe/living_universe_background.dart';

/// Phase 2 - Flagship Splash Screen
/// Features Living Universe background, large NEXORA logo with triple animated glow,
/// elegant logo pulse, premium typography, zero spinners/progress bars,
/// and smooth fade transition into the Welcome Screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _fadeController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // 1. Logo Pulse Controller (Smooth 2-second breathing pulse)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // 2. Triple Glow Pulse Controller (3.2-second wave)
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    // 3. Screen Fade-Out Transition Controller
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1.0,
    );

    // Fade smoothly into next screen after initialization (~3.5 seconds)
    _navigationTimer = Timer(const Duration(milliseconds: 3500), _navigateToNextScreen);
  }

  void _navigateToNextScreen() {
    if (!mounted) return;
    _fadeController.reverse().then((_) async {
      if (!mounted) return;
      try {
        final currentUser = AuthService.currentUser;
        if (currentUser == null) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
          return;
        }

        try {
          await currentUser.reload();
        } catch (_) {}

        if (!mounted) return;

        final user = AuthService.currentUser;
        if (user == null) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
          return;
        }

        final isEmailProvider = user.providerData.any((p) => p.providerId == 'password');
        if (isEmailProvider && !user.emailVerified) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
          return;
        }

        final isComplete = await FirestoreService.isProfileComplete(user.uid);
        if (!mounted) return;

        if (isComplete) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
        }
      } catch (e) {
        debugPrint('[SplashScreen] Safe fallback navigation error: $e');
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
        }
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _pulseController.dispose();
    _glowController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 600;

    // Adaptive logo sizing (280–320px for desktop/tablet, 220–260px for mobile)
    final logoSize = isMobile
        ? (screenSize.width * 0.58).clamp(200.0, 260.0)
        : (screenSize.width * 0.22).clamp(280.0, 320.0);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      body: LivingUniverseBackground(
        starCount: 340,
        child: FadeTransition(
          opacity: _fadeController,
          child: Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Triple Glow + Pulsing NEXORA Logo
                  AnimatedBuilder(
                    animation: Listenable.merge([_pulseController, _glowController]),
                    builder: (context, child) {
                      final scale = 1.0 + (_pulseController.value * 0.06);
                      final glowVal = _glowController.value;

                      return Transform.scale(
                        scale: scale,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Glow Layer 1: Cyber Cyan Outer Glow
                            Container(
                              width: logoSize * (1.35 + glowVal * 0.15),
                              height: logoSize * (1.35 + glowVal * 0.15),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.cyberCyan.withAlpha((110 * (1 - glowVal * 0.3)).toInt()),
                                    AppColors.cyberCyan.withAlpha(0),
                                  ],
                                ),
                              ),
                            ),

                            // Glow Layer 2: Cosmic Purple Middle Glow
                            Container(
                              width: logoSize * (1.20 + (1 - glowVal) * 0.12),
                              height: logoSize * (1.20 + (1 - glowVal) * 0.12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.neonPurple.withAlpha((90 * glowVal).toInt()),
                                    AppColors.neonPurple.withAlpha(0),
                                  ],
                                ),
                              ),
                            ),

                            // Glow Layer 3: Soft Cotton-Candy Pink Inner Glow
                            Container(
                              width: logoSize * (1.08 + glowVal * 0.08),
                              height: logoSize * (1.08 + glowVal * 0.08),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    const Color(0xFFFFB7D5).withAlpha((130 * (1 - glowVal * 0.2)).toInt()),
                                    const Color(0xFFFFB7D5).withAlpha(0),
                                  ],
                                ),
                              ),
                            ),

                            // Master Brand Logo Image
                            Image.asset(
                              'assets/logo/nexora_logo.png',
                              width: logoSize,
                              height: logoSize,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: logoSize,
                                  height: logoSize,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.cyberCyan,
                                        AppColors.neonPurple,
                                        Color(0xFFFFB7D5),
                                      ],
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome_rounded,
                                    size: logoSize * 0.45,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Premium Brand Title Typography
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        AppColors.cyberCyan,
                        Colors.white,
                        Color(0xFFFFB7D5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: Text(
                      'NEXORA',
                      style: TextStyle(
                        fontSize: isMobile ? 36 : 48,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tagline Typography
                  Text(
                    'Your AI Companion for Life',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 18,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 2.2,
                      color: AppColors.textSecondary.withAlpha(220),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}