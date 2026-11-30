import 'package:flutter/material.dart';
import 'social_section.dart';

class SocialLoginButtons extends StatelessWidget {
  final VoidCallback? onGoogle;
  final VoidCallback? onApple;
  final VoidCallback? onPhone;

  const SocialLoginButtons({
    super.key,
    this.onGoogle,
    this.onApple,
    this.onPhone,
  });

  @override
  Widget build(BuildContext context) {
    return SocialSection(
      onGoogle: onGoogle,
      onApple: onApple,
      onPhone: onPhone,
    );
  }
}

