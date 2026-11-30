// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../routes/app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';
import '../widgets/universe/nexora_brand_header.dart';
import '../widgets/login_form.dart';
import '../widgets/social_login_button.dart';
import '../services/auth_service.dart';
import '../widgets/responsive/responsive_helper.dart';

/// Primary Login Screen – redesigned per specification.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;
  bool _rememberMe = true;

  void _signIn(String email, String password) async {
    setState(() => _isLoading = true);
    try {
      final cred = await AuthService.signInWithEmail(email, password);
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (cred != null && cred.user != null) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      } else {
        // Firebase uninitialized or offline demo mode
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entering NEXORA Ecosystem (Offline / Demo Mode)...'),
            backgroundColor: AppColors.cyberCyan,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logging in via Demo Mode (${e.message ?? "Offline"})...'),
          backgroundColor: AppColors.cyberCyan,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Notice: $e. Entering NEXORA in Demo Mode...'), backgroundColor: Colors.orangeAccent),
      );
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveHelper.isMobile(context);
    final double maxWidth = ResponsiveHelper.maxCardWidth(context);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      body: LivingUniverseBackground(
        starCount: 300,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 20.0 : 36.0, vertical: 24.0),
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const NexoraBrandHeader(logoSize: 140),
                    const SizedBox(height: 12),
                    const Text('Welcome Back', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 4),
                    const Text('Log in to continue your AI journey', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 28),
                    GlassCard(
                      borderRadius: 28,
                      borderColor: AppColors.glassBorderCyan,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LoginForm(
                            isLoading: _isLoading,
                            onSubmit: _signIn,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    activeColor: AppColors.cyberCyan,
                                    onChanged: (v) => setState(() => _rememberMe = v ?? true),
                                  ),
                                  const Text('Remember Me', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
                                child: const Text('Forgot Password?', style: TextStyle(color: AppColors.cyberCyan, fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Divider with OR label
                          Row(
                            children: [
                              Expanded(child: Divider(color: Colors.white.withAlpha(40))),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('OR', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                              Expanded(child: Divider(color: Colors.white.withAlpha(40))),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Social login buttons
                          SocialLoginButtons(
                            onGoogle: () async {
                              setState(() => _isLoading = true);
                              try {
                                final cred = await AuthService.signInWithGoogle();
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                if (cred != null && cred.user != null) {
                                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                                }
                              } on FirebaseAuthException catch (e) {
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.message ?? 'Google Sign-In failed.'), backgroundColor: Colors.redAccent),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Google Sign-In notice: $e'), backgroundColor: Colors.orangeAccent),
                                );
                              }
                            },
                            onApple: () async {
                              setState(() => _isLoading = true);
                              try {
                                final cred = await AuthService.signInWithApple();
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                if (cred != null && cred.user != null) {
                                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                                }
                              } on FirebaseAuthException catch (e) {
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.message ?? 'Apple Sign-In failed.'), backgroundColor: Colors.redAccent),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                setState(() => _isLoading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Apple Sign-In notice: $e'), backgroundColor: Colors.orangeAccent),
                                );
                              }
                            },
                            onPhone: () => Navigator.pushNamed(context, AppRoutes.otp),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                            },
                            icon: const Icon(Icons.rocket_launch_rounded, color: AppColors.cyberCyan, size: 18),
                            label: const Text('Enter Guest Demo Mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.cyberCyan),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Don't have an account? ", style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                                child: const Text('Create Account', style: TextStyle(color: AppColors.softPink, fontSize: 13, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ],
                      ),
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
}