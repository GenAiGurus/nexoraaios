import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

typedef CustomButton = CustomGlassButton;

class CustomGlassButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isPrimary;
  final bool isLoading;
  final double height;
  final double? width;
  final Gradient? gradient;

  const CustomGlassButton({
    super.key,
    required this.text,
    this.onTap,
    this.onPressed,
    this.icon,
    this.isPrimary = true,
    this.isLoading = false,
    this.height = 54,
    this.width,
    this.gradient,
  });

  VoidCallback? get _action => onPressed ?? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ??
        (isPrimary
            ? const LinearGradient(
                colors: [AppColors.cyberCyan, AppColors.neonPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null);

    return SizedBox(
      height: height,
      width: width ?? double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : _action,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: effectiveGradient,
              color: isPrimary ? null : AppColors.glassWhite15,
              border: Border.all(
                color: isPrimary
                    ? AppColors.cyberCyan.withAlpha(150)
                    : AppColors.glassBorder,
                width: 1.2,
              ),
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: AppColors.cyberCyan.withAlpha(60),
                        blurRadius: 16,
                        spreadRadius: -2,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                else ...[
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}