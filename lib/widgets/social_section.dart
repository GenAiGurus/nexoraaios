import 'package:flutter/material.dart';

class SocialSection extends StatelessWidget {
  const SocialSection({super.key});

  Widget socialButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        label: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: Colors.white.withOpacity(.15),
          ),
          backgroundColor: Colors.white.withOpacity(.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        Row(
          children: [

            const Expanded(
              child: Divider(
                color: Colors.white24,
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                "OR",
                style: TextStyle(
                  color: Colors.white.withOpacity(.7),
                ),
              ),
            ),

            const Expanded(
              child: Divider(
                color: Colors.white24,
              ),
            ),

          ],
        ),

        const SizedBox(height: 22),

        socialButton(
          icon: Icons.g_mobiledata,
          text: "Continue with Google",
          onTap: () {},
        ),

        const SizedBox(height: 14),

        socialButton(
          icon: Icons.apple,
          text: "Continue with Apple",
          onTap: () {},
        ),
      ],
    );
  }
}