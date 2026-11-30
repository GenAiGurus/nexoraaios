import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

/// Phase 3 - Forgot Password Reset Screen (Zero Hardcoded Bypass)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isEmailReset = true;
  bool _isLoading = false;
  bool _isSent = false;

  String _selectedCountryCode = '+91';
  final List<Map<String, String>> _countryCodes = [
    {'name': 'India', 'code': '+91', 'flag': '🇮🇳'},
    {'name': 'United States', 'code': '+1', 'flag': '🇺🇸'},
    {'name': 'United Kingdom', 'code': '+44', 'flag': '🇬🇧'},
    {'name': 'United Arab Emirates', 'code': '+971', 'flag': '🇦🇪'},
    {'name': 'Singapore', 'code': '+65', 'flag': '🇸🇬'},
    {'name': 'Germany', 'code': '+49', 'flag': '🇩🇪'},
    {'name': 'Australia', 'code': '+61', 'flag': '🇦🇺'},
    {'name': 'Canada', 'code': '+1', 'flag': '🇨🇦'},
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    if (_isEmailReset) {
      final email = _emailController.text.trim();
      try {
        final success = await AuthService.sendPasswordResetEmail(email);
        if (!mounted) return;
        setState(() => _isLoading = false);

        if (success == true) {
          setState(() => _isSent = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password reset link sent to your email address.'),
              backgroundColor: AppColors.emeraldGreen,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to send reset email. Please check your address.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Password reset request failed.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reset notice: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } else {
      // Phone OTP Reset Flow
      final phone = _phoneController.text.trim();
      if (phone.isEmpty || phone.length < 7) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid mobile number.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      final fullNumber = '$_selectedCountryCode$phone';
      setState(() => _isLoading = false);
      Navigator.pushNamed(context, AppRoutes.otp, arguments: fullNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      body: LivingUniverseBackground(
        starCount: 280,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 20.0 : 32.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 480),
                child: GlassCard(
                  borderRadius: 28,
                  borderColor: AppColors.glassBorderPink,
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Header Icon
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.softPink.withAlpha(40),
                            border: Border.all(color: AppColors.softPink),
                          ),
                          child: const Icon(
                            Icons.lock_reset_rounded,
                            size: 38,
                            color: AppColors.softPink,
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          'Reset Password',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isSent
                              ? 'Reset instructions have been dispatched to your email. Check your inbox.'
                              : 'Select your preferred reset option to recover your account.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 24),

                        if (!_isSent) ...[
                          // Mode Switcher
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: const Center(child: Text('Email Reset')),
                                  selected: _isEmailReset,
                                  selectedColor: AppColors.cyberCyan,
                                  labelStyle: TextStyle(
                                    color: _isEmailReset ? AppColors.spaceDarkBg : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  onSelected: (sel) => setState(() => _isEmailReset = true),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ChoiceChip(
                                  label: const Center(child: Text('Phone OTP')),
                                  selected: !_isEmailReset,
                                  selectedColor: AppColors.softPink,
                                  labelStyle: TextStyle(
                                    color: !_isEmailReset ? AppColors.spaceDarkBg : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  onSelected: (sel) => setState(() => _isEmailReset = false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          if (_isEmailReset)
                            CustomTextField(
                              controller: _emailController,
                              label: 'Account Email',
                              hint: 'user@example.com',
                              prefixIcon: Icons.email_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Please enter your email';
                                final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                if (!regex.hasMatch(v.trim())) return 'Enter a valid email address';
                                return null;
                              },
                            )
                          else ...[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Mobile Number',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(60),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withAlpha(30)),
                              ),
                              child: Row(
                                children: [
                                  DropdownButton<String>(
                                    value: _selectedCountryCode,
                                    dropdownColor: AppColors.spaceDarkBg,
                                    underline: const SizedBox(),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    items: _countryCodes.map((c) {
                                      return DropdownMenuItem<String>(
                                        value: c['code']!,
                                        child: Text('${c['flag']} ${c['code']}'),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedCountryCode = val);
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      style: const TextStyle(color: Colors.white, fontSize: 16),
                                      decoration: const InputDecoration(
                                        hintText: '98765 43210',
                                        hintStyle: TextStyle(color: AppColors.textMuted),
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),

                          CustomButton(
                            text: _isEmailReset ? 'Send Reset Link' : 'Send Reset OTP',
                            isLoading: _isLoading,
                            onPressed: _handleReset,
                          ),
                        ],
                        const SizedBox(height: 20),

                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                          child: const Text(
                            '← Return to Sign In',
                            style: TextStyle(
                              color: AppColors.cyberCyan,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
