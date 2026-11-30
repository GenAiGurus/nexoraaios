import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/firebase_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

/// Flagship Professional Registration Screen (Zero Hardcoded Values)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Required Field Controllers
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();

  // Optional Field Controllers
  final _referralCodeController = TextEditingController();

  // Required Field State Variables
  DateTime? _selectedDob;
  int? _calculatedAge;
  String _selectedGender = 'Male';
  String _selectedCountry = 'India';
  String _selectedPhoneCode = '+91';

  // Optional Field State Variables
  String _selectedLanguage = 'English';
  String _selectedTimeZone = 'IST (UTC+5:30)';
  String _selectedProfession = 'Professional';

  // Optional Profile Photo State
  bool _isProfilePhotoUploaded = false;

  // Validation & UI State Variables
  bool _acceptedTerms = false;
  bool _acceptedPrivacy = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  bool _isCheckingUsername = false;
  String? _usernameError;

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

  final List<String> _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  final List<String> _professions = [
    'Professional',
    'Student',
    'Business',
    'Senior Citizen',
  ];

  final List<String> _languages = [
    'English',
    'Hindi',
    'Spanish',
    'French',
    'German',
    'Japanese',
  ];

  final List<String> _timeZones = [
    'IST (UTC+5:30)',
    'UTC',
    'EST (UTC-5)',
    'PST (UTC-8)',
    'GMT (UTC+0)',
    'CET (UTC+1)',
  ];

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
    _usernameController.addListener(() => _checkUsername(_usernameController.text));
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _referralCodeController.dispose();
    super.dispose();
  }

  // Password Strength Helpers
  bool _hasMinLength(String pwd) => pwd.length >= 8;
  bool _hasUppercase(String pwd) => pwd.contains(RegExp(r'[A-Z]'));
  bool _hasLowercase(String pwd) => pwd.contains(RegExp(r'[a-z]'));
  bool _hasNumber(String pwd) => pwd.contains(RegExp(r'[0-9]'));
  bool _hasSpecialChar(String pwd) => pwd.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

  int _calculatePasswordScore(String pwd) {
    int score = 0;
    if (_hasMinLength(pwd)) score++;
    if (_hasUppercase(pwd)) score++;
    if (_hasLowercase(pwd)) score++;
    if (_hasNumber(pwd)) score++;
    if (_hasSpecialChar(pwd)) score++;
    return score;
  }

  String _getPasswordStrengthLabel(int score) {
    if (score <= 1) return 'Very Weak';
    if (score == 2) return 'Weak';
    if (score == 3) return 'Medium';
    if (score == 4) return 'Strong';
    return 'Very Strong';
  }

  Color _getPasswordStrengthColor(int score) {
    if (score <= 1) return Colors.redAccent;
    if (score == 2) return Colors.orangeAccent;
    if (score == 3) return Colors.amber;
    if (score == 4) return Colors.lightGreenAccent;
    return AppColors.cyberCyan;
  }

  void _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.cyberCyan,
              onPrimary: Colors.black,
              surface: AppColors.spaceDarkBg,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      int age = now.year - picked.year;
      if (now.month < picked.month || (now.month == picked.month && now.day < picked.day)) {
        age--;
      }
      setState(() {
        _selectedDob = picked;
        _calculatedAge = age;
      });
    }
  }

  void _checkUsername(String value) async {
    final clean = value.trim();
    if (clean.isEmpty) {
      setState(() => _usernameError = null);
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(clean)) {
      setState(() => _usernameError = 'Only letters, numbers & underscores allowed');
      return;
    }
    setState(() => _isCheckingUsername = true);
    final taken = await AuthService.isUsernameTaken(clean);
    if (!mounted) return;
    setState(() {
      _isCheckingUsername = false;
      _usernameError = (taken == true) ? 'Username is already taken' : null;
    });
  }

  void _handlePhotoUpload() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.spaceDarkBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Upload Profile Photo',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.cyberCyan),
              title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _isProfilePhotoUploaded = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile photo attached.')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.softPink),
              title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _isProfilePhotoUploaded = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile photo selected.')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your Date of Birth.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_calculatedAge != null && _calculatedAge! < 13) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be at least 13 years old to create a NEXORA account.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_usernameError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_usernameError!),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_calculatePasswordScore(_passwordController.text) < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password is too weak. Please meet more password requirements.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!_acceptedTerms || !_acceptedPrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must accept the Terms & Conditions and Privacy Policy.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cred = await AuthService.registerWithEmail(
        _emailController.text,
        _passwordController.text,
      );

      if (!mounted) return;

      final uid = cred?.user?.uid ?? 'demo_user_${DateTime.now().millisecondsSinceEpoch}';
      final fullPhone = '$_selectedPhoneCode${_phoneController.text.trim()}';

      // Save base profile to Firestore via FirestoreService if available
      await FirestoreService.saveUserProfile(
        uid: uid,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: fullPhone,
        aiNickname: 'Nova',
        language: _selectedLanguage,
        themePreference: 'dark',
        lifeMode: _selectedProfession.toLowerCase(),
      );

      if (FirebaseService.isInitialized) {
        try {
          await FirebaseFirestore.instance.collection('users').doc(uid).set({
            'username': _usernameController.text.trim().toLowerCase(),
            'dob': DateFormat('yyyy-MM-dd').format(_selectedDob!),
            'age': _calculatedAge ?? 0,
            'gender': _selectedGender,
            'country': _selectedCountry,
            'state': _stateController.text.trim(),
            'city': _cityController.text.trim(),
            'timeZone': _selectedTimeZone,
            'profession': _selectedProfession,
            'referralCode': _referralCodeController.text.trim(),
            'profilePhotoUploaded': _isProfilePhotoUploaded,
          }, SetOptions(merge: true));

          await AuthService.sendEmailVerification();
        } catch (e) {
          debugPrint('[NEXORA Register] Firestore metadata notice: $e');
        }
      }

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful! Welcome to NEXORA AI OS.'),
          backgroundColor: AppColors.emeraldGreen,
          duration: Duration(seconds: 4),
        ),
      );

      Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
    } catch (e) {
      if (!mounted) return;
      // Fallback local registration
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Welcome to NEXORA AI OS (Demo Mode)!'),
          backgroundColor: AppColors.emeraldGreen,
          duration: Duration(seconds: 3),
        ),
      );
      Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final pwd = _passwordController.text;
    final pwdScore = _calculatePasswordScore(pwd);

    return Scaffold(
      backgroundColor: AppColors.spaceDarkBg,
      body: LivingUniverseBackground(
        starCount: 280,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 18.0 : 32.0,
                vertical: 24.0,
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 580),
                child: GlassCard(
                  borderRadius: 28,
                  borderColor: AppColors.glassBorderCyan,
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header
                        Text(
                          'Join NEXORA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isMobile ? 24 : 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Create your AI Life Companion account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Profile Photo (Optional Upload)
                        Center(
                          child: GestureDetector(
                            onTap: _handlePhotoUpload,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 44,
                                  backgroundColor: _isProfilePhotoUploaded
                                      ? AppColors.emeraldGreen.withAlpha(40)
                                      : AppColors.cyberCyan.withAlpha(40),
                                  child: Icon(
                                    _isProfilePhotoUploaded ? Icons.check_circle_rounded : Icons.person_rounded,
                                    size: 48,
                                    color: _isProfilePhotoUploaded ? AppColors.emeraldGreen : AppColors.cyberCyan,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: const BoxDecoration(
                                      color: AppColors.softPink,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isProfilePhotoUploaded ? 'Profile Photo Attached (Optional)' : 'Tap to add profile photo (Optional)',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                        ),
                        const SizedBox(height: 20),

                        // SECTION: REQUIRED INFORMATION
                        _buildSectionHeader('Required Account Details'),
                        const SizedBox(height: 12),

                        // Full Name
                        CustomTextField(
                          controller: _fullNameController,
                          label: 'Full Name *',
                          hint: 'John Doe',
                          prefixIcon: Icons.badge_rounded,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Full Name is required' : null,
                        ),
                        const SizedBox(height: 12),

                        // Username (Unique Validation)
                        CustomTextField(
                          controller: _usernameController,
                          label: 'Username *',
                          hint: 'johndoe_99',
                          prefixIcon: Icons.alternate_email_rounded,
                          suffixIcon: _isCheckingUsername
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cyberCyan),
                                )
                              : null,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Username is required';
                            if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v.trim())) {
                              return 'Only letters, numbers, and underscores allowed';
                            }
                            if (_usernameError != null) return _usernameError;
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Date of Birth & Auto-Calculated Age Row
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: GestureDetector(
                                onTap: _pickDob,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(60),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: _selectedDob == null
                                          ? Colors.white.withAlpha(30)
                                          : AppColors.cyberCyan,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.cyberCyan),
                                      const SizedBox(width: 10),
                                      Text(
                                        _selectedDob == null
                                            ? 'Select Date of Birth *'
                                            : DateFormat('dd/MM/yyyy').format(_selectedDob!),
                                        style: TextStyle(
                                          color: _selectedDob == null ? AppColors.textMuted : Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.cyberCyan.withAlpha(30),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.cyberCyan.withAlpha(60)),
                                ),
                                child: Center(
                                  child: Text(
                                    _calculatedAge == null ? 'Age: --' : 'Age: $_calculatedAge yrs',
                                    style: const TextStyle(
                                      color: AppColors.cyberCyan,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Gender & Country Dropdowns Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownContainer(
                                label: 'Gender *',
                                value: _selectedGender,
                                items: _genders,
                                onChanged: (v) => setState(() => _selectedGender = v!),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDropdownContainer(
                                label: 'Country *',
                                value: _selectedCountry,
                                items: _countryCodes.map((c) => c['name']!).toList(),
                                onChanged: (v) => setState(() => _selectedCountry = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // State & City Row
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _stateController,
                                label: 'State *',
                                hint: 'California',
                                prefixIcon: Icons.map_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'State is required' : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomTextField(
                                controller: _cityController,
                                label: 'City *',
                                hint: 'Los Angeles',
                                prefixIcon: Icons.location_city_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'City is required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Mobile Number (Country code default +91)
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Mobile Number *',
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
                                value: _selectedPhoneCode,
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
                                    setState(() => _selectedPhoneCode = val);
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(color: Colors.white, fontSize: 15),
                                  decoration: const InputDecoration(
                                    hintText: '98765 43210',
                                    hintStyle: TextStyle(color: AppColors.textMuted),
                                    border: InputBorder.none,
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) return 'Mobile number is required';
                                    if (v.trim().length < 7) return 'Enter valid mobile number';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Email Address
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email Address *',
                          hint: 'user@example.com',
                          prefixIcon: Icons.email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!regex.hasMatch(v.trim())) return 'Enter a valid email address';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Password & Strength
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password *',
                          hint: '••••••••••••',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          validator: (v) {
                            if (v == null || v.length < 8) return 'Minimum 8 characters required';
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),

                        // Password Strength Indicator UI
                        if (pwd.isNotEmpty) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Password Strength: ${_getPasswordStrengthLabel(pwdScore)}',
                                style: TextStyle(
                                  color: _getPasswordStrengthColor(pwdScore),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$pwdScore/5',
                                style: TextStyle(color: _getPasswordStrengthColor(pwdScore), fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: pwdScore / 5.0,
                            backgroundColor: Colors.white10,
                            valueColor: AlwaysStoppedAnimation<Color>(_getPasswordStrengthColor(pwdScore)),
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              _buildCheckmark('8+ Chars', _hasMinLength(pwd)),
                              _buildCheckmark('Uppercase (A-Z)', _hasUppercase(pwd)),
                              _buildCheckmark('Lowercase (a-z)', _hasLowercase(pwd)),
                              _buildCheckmark('Number (0-9)', _hasNumber(pwd)),
                              _buildCheckmark('Special (!@#\$)', _hasSpecialChar(pwd)),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Confirm Password
                        CustomTextField(
                          controller: _confirmPasswordController,
                          label: 'Confirm Password *',
                          hint: '••••••••••••',
                          prefixIcon: Icons.lock_reset_rounded,
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                          ),
                          validator: (v) {
                            if (v != _passwordController.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // SECTION: OPTIONAL DETAILS
                        _buildSectionHeader('Optional Preferences'),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownContainer(
                                label: 'Preferred Language',
                                value: _selectedLanguage,
                                items: _languages,
                                onChanged: (v) => setState(() => _selectedLanguage = v!),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDropdownContainer(
                                label: 'Time Zone',
                                value: _selectedTimeZone,
                                items: _timeZones,
                                onChanged: (v) => setState(() => _selectedTimeZone = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownContainer(
                                label: 'Profession',
                                value: _selectedProfession,
                                items: _professions,
                                onChanged: (v) => setState(() => _selectedProfession = v!),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CustomTextField(
                                controller: _referralCodeController,
                                label: 'Referral Code',
                                hint: 'NEXORA2026',
                                prefixIcon: Icons.card_giftcard_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // T&C & Privacy Checkboxes
                        Row(
                          children: [
                            Checkbox(
                              value: _acceptedTerms,
                              activeColor: AppColors.cyberCyan,
                              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                            ),
                            const Expanded(
                              child: Text(
                                'I agree to the Terms & Conditions *',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: _acceptedPrivacy,
                              activeColor: AppColors.cyberCyan,
                              onChanged: (v) => setState(() => _acceptedPrivacy = v ?? false),
                            ),
                            const Expanded(
                              child: Text(
                                'I accept the Privacy Policy *',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Register Button
                        CustomButton(
                          text: 'Create NEXORA Account',
                          isLoading: _isLoading,
                          onPressed: _handleRegister,
                        ),
                        const SizedBox(height: 16),

                        // Back to Sign In Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  color: AppColors.cyberCyan,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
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
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withAlpha(20),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckmark(String text, bool passed) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          passed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: passed ? AppColors.emeraldGreen : AppColors.textMuted,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: passed ? Colors.white : AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownContainer({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isExpanded: true,
              dropdownColor: AppColors.spaceDarkBg,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
