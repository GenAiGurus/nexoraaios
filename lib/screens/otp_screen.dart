import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

/// Phase 3 - Phone OTP Verification Screen (Zero Hardcoded Bypass)
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final TextEditingController _phoneInputController = TextEditingController();

  String _selectedCountryCode = '+91'; // Default India (+91)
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

  int _counter = 60;
  Timer? _timer;
  bool _isLoading = false;
  bool _isVerified = false;
  bool _codeSent = false;
  String _verificationId = '';
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.isNotEmpty && _phoneInputController.text.isEmpty) {
        for (var country in _countryCodes) {
          final code = country['code']!;
          if (args.startsWith(code)) {
            _selectedCountryCode = code;
            _phoneInputController.text = args.substring(code.length);
            break;
          }
        }
      }
      _isInit = false;
    }
  }

  void _startCountdown() {
    _counter = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_counter > 0) {
        setState(() => _counter--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneInputController.dispose();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _sendOtpCode() async {
    final phone = _phoneInputController.text.trim();
    if (phone.isEmpty || phone.length < 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid mobile number.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final fullPhoneNumber = '$_selectedCountryCode$phone';

    try {
      await AuthService.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        onVerificationCompleted: (cred) async {
          if (!mounted) return;
          setState(() {
            _isVerified = true;
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Phone number auto-verified successfully!'),
              backgroundColor: AppColors.emeraldGreen,
            ),
          );
          await Future.delayed(const Duration(milliseconds: 600));
          if (mounted) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
          }
        },
        onVerificationFailed: (e) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification Failed: ${e.message ?? e.code}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        },
        onCodeSent: (vId, resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = vId;
            _codeSent = true;
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP Verification Code sent to your mobile.'),
              backgroundColor: AppColors.cyberCyan,
            ),
          );
          _startCountdown();
        },
        onCodeAutoRetrievalTimeout: (vId) {
          _verificationId = vId;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send OTP: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _verifyOtp() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter all 6 digits of the OTP code.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_verificationId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification ID missing. Please request a new OTP code.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cred = await AuthService.verifyOtp(_verificationId, code);

      if (!mounted) return;

      if (cred != null && cred.user != null) {
        setState(() {
          _isLoading = false;
          _isVerified = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP Verified Successfully!'),
            backgroundColor: AppColors.emeraldGreen,
          ),
        );
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid OTP code. Please try again.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Invalid OTP code.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP verification failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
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
                  borderColor: AppColors.glassBorderCyan,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      // Header Icon
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isVerified
                              ? AppColors.emeraldGreen.withAlpha(40)
                              : AppColors.cyberCyan.withAlpha(40),
                          border: Border.all(
                            color: _isVerified ? AppColors.emeraldGreen : AppColors.cyberCyan,
                          ),
                        ),
                        child: Icon(
                          _isVerified ? Icons.check_circle_rounded : Icons.phone_android_rounded,
                          size: 38,
                          color: _isVerified ? AppColors.emeraldGreen : AppColors.cyberCyan,
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        _isVerified
                            ? 'Verification Successful!'
                            : (_codeSent ? 'Enter OTP Code' : 'Phone OTP Verification'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isVerified
                            ? 'Your phone number has been verified successfully.'
                            : (_codeSent
                                ? 'Enter 6-digit code sent to $_selectedCountryCode ${_phoneInputController.text}'
                                : 'Select country and enter mobile number to receive verification code.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 28),

                      if (!_codeSent && !_isVerified) ...[
                        // Country Selector & Phone Number Input
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                                items: _countryCodes.map((country) {
                                  return DropdownMenuItem<String>(
                                    value: country['code']!,
                                    child: Text('${country['flag']} ${country['code']}'),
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
                                  controller: _phoneInputController,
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
                        const SizedBox(height: 24),
                        CustomButton(
                          text: 'Send Verification Code',
                          isLoading: _isLoading,
                          onPressed: _sendOtpCode,
                        ),
                      ],

                      if (_codeSent && !_isVerified) ...[
                        // 6-digit OTP Inputs Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(6, (index) {
                            return SizedBox(
                              width: 48,
                              height: 58,
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  filled: true,
                                  fillColor: Colors.black.withAlpha(60),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.white.withAlpha(40),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.cyberCyan,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onChanged: (val) {
                                  if (val.isNotEmpty && index < 5) {
                                    _focusNodes[index + 1].requestFocus();
                                  } else if (val.isEmpty && index > 0) {
                                    _focusNodes[index - 1].requestFocus();
                                  }
                                  if (index == 5 && val.isNotEmpty) {
                                    _verifyOtp();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        // Countdown & Resend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _counter > 0
                                  ? 'Resend OTP in 00:${_counter.toString().padLeft(2, '0')}'
                                  : "Didn't receive code?",
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            if (_counter == 0) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _sendOtpCode,
                                child: const Text(
                                  'Resend OTP',
                                  style: TextStyle(
                                    color: AppColors.cyberCyan,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 28),

                        CustomButton(
                          text: 'Verify & Continue',
                          isLoading: _isLoading,
                          onPressed: _verifyOtp,
                        ),
                      ],
                    ],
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
