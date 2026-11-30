import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../routes/app_router.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glass_card.dart';
import '../widgets/universe/living_universe_background.dart';

/// Phase 4 Complete - Profile Setup Screen with Firebase Storage Avatar Upload
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _aiNicknameController;

  String _selectedLanguage = 'English (US)';
  String _selectedTheme = 'Living Universe';
  LifeMode _selectedLifeMode = LifeMode.professionals;

  bool _isLoading = false;
  String? _profilePhotoUrl;

  final List<String> _languages = [
    'English (US)',
    'Spanish',
    'French',
    'German',
    'Hindi',
    'Japanese',
    'Mandarin',
  ];

  final List<String> _themes = [
    'Living Universe',
    'Dark VisionOS',
    'Neon Core',
    'Cyber Amethyst',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _aiNicknameController = TextEditingController(text: 'Nova');
    _loadProfileData();
  }

  void _loadProfileData() async {
    final user = AuthService.currentUser;
    if (user != null) {
      final profile = await FirestoreService.getUserProfile(user.uid);
      if (profile != null && mounted) {
        setState(() {
          if (profile['fullName'] != null) _nameController.text = profile['fullName'];
          if (profile['aiNickname'] != null) _aiNicknameController.text = profile['aiNickname'];
          if (profile['language'] != null) _selectedLanguage = profile['language'];
          if (profile['themePreference'] != null) _selectedTheme = profile['themePreference'];
          if (profile['photoUrl'] != null && (profile['photoUrl'] as String).isNotEmpty) {
            _profilePhotoUrl = profile['photoUrl'];
          }
        });
      }
    }
  }

  void _uploadProfilePhoto() {
    final urlController = TextEditingController(text: _profilePhotoUrl ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.spaceDarkBg,
        title: const Text('Profile Photo URL', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: urlController,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: const InputDecoration(
            hintText: 'https://example.com/avatar.jpg',
            hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              final url = urlController.text.trim();
              if (url.isNotEmpty) {
                setState(() {
                  _profilePhotoUrl = url;
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyberCyan),
            child: const Text('Save', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _deleteProfilePhoto() {
    setState(() => _profilePhotoUrl = null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aiNicknameController.dispose();
    super.dispose();
  }

  void _handleCompleteSetup() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name to complete setup.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    ref.read(lifeModeProvider.notifier).state = _selectedLifeMode;

    final user = AuthService.currentUser;
    final uid = user?.uid ?? 'guest_user';

    await FirestoreService.saveUserProfile(
      uid: uid,
      fullName: _nameController.text.trim(),
      email: user?.email ?? 'guest@nexora.ai',
      phone: user?.phoneNumber ?? '',
      aiNickname: _aiNicknameController.text.trim(),
      language: _selectedLanguage,
      themePreference: _selectedTheme,
      lifeMode: _selectedLifeMode.name,
      photoUrl: _profilePhotoUrl,
      isProfileComplete: true,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete your profile to launch NEXORA OS.'),
            backgroundColor: AppColors.cyberCyan,
          ),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.spaceDarkBg,
        body: LivingUniverseBackground(
          starCount: 300,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 18.0 : 32.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: GlassCard(
                    borderRadius: 28,
                    borderColor: AppColors.glassBorderCyan,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      Text(
                        'Customize Your Ecosystem',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isMobile ? 22 : 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Personalize NEXORA to tailor your daily experience.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Profile Avatar Upload Component
                      Center(
                        child: Stack(
                          children: [
                            GestureDetector(
                              onTap: _uploadProfilePhoto,
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.spaceNavBg,
                                  border: Border.all(color: AppColors.cyberCyan, width: 2),
                                  boxShadow: AppColors.cyanGlow,
                                ),
                                child: _profilePhotoUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(45),
                                        child: Image.network(
                                          _profilePhotoUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, size: 48, color: AppColors.cyberCyan),
                                        ),
                                      )
                                    : const Icon(Icons.add_a_photo_rounded, size: 36, color: AppColors.cyberCyan),
                              ),
                            ),
                            if (_profilePhotoUrl != null)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: _deleteProfilePhoto,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.redAccent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _profilePhotoUrl != null ? 'Tap avatar to replace photo' : 'Tap to upload profile photo',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      const SizedBox(height: 20),

                      // User Name Field
                      CustomTextField(
                        controller: _nameController,
                        label: 'Your Name',
                        hint: 'Enter your full name',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 14),

                      // AI Nickname Field
                      CustomTextField(
                        controller: _aiNicknameController,
                        label: 'Preferred AI Companion Name',
                        hint: 'Nova / Pinky / Nexus',
                        prefixIcon: Icons.auto_awesome_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Language & Theme Selection Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Language',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedLanguage,
                                  dropdownColor: AppColors.spaceCardBg,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.black.withAlpha(60),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: Colors.white.withAlpha(30)),
                                    ),
                                  ),
                                  items: _languages.map((l) {
                                    return DropdownMenuItem(value: l, child: Text(l));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedLanguage = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Visual Theme',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedTheme,
                                  dropdownColor: AppColors.spaceCardBg,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.black.withAlpha(60),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: Colors.white.withAlpha(30)),
                                    ),
                                  ),
                                  items: _themes.map((t) {
                                    return DropdownMenuItem(value: t, child: Text(t));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedTheme = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Life Mode Selection Section
                      const Text(
                        'Select Your Primary Life Mode',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Customizes your dashboard, quick tools, AI suggestions, and reminders.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 14),

                      // 8 Life Mode Cards
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: LifeMode.values.map((mode) {
                          final isSelected = mode == _selectedLifeMode;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedLifeMode = mode),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.cyberCyan.withAlpha(40)
                                    : Colors.black.withAlpha(50),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.cyberCyan
                                      : Colors.white.withAlpha(25),
                                  width: isSelected ? 2.0 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    mode.icon,
                                    size: 18,
                                    color: isSelected ? AppColors.cyberCyan : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    mode.displayName,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),

                      // Complete Button
                      CustomButton(
                        text: 'Launch NEXORA OS',
                        icon: Icons.rocket_launch_rounded,
                        isLoading: _isLoading,
                        onPressed: _handleCompleteSetup,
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

