import 'package:flutter/material.dart';
import 'custom_button.dart';
import 'custom_textfield.dart';

class LoginForm extends StatefulWidget {
  final bool isLoading;
  final Function(String email, String password)? onSubmit;
  final VoidCallback? onLogin;

  const LoginForm({
    super.key,
    this.isLoading = false,
    this.onSubmit,
    this.onLogin,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomGlassTextField(
          label: 'Email',
          hint: 'Email Address',
          prefixIcon: Icons.email_outlined,
          controller: emailController,
        ),
        const SizedBox(height: 18),
        CustomGlassTextField(
          label: 'Password',
          hint: 'Password',
          prefixIcon: Icons.lock_outline,
          controller: passwordController,
          obscureText: true,
        ),
        const SizedBox(height: 24),
        CustomGlassButton(
          text: widget.isLoading ? 'Signing in...' : 'Continue',
          onTap: widget.isLoading
              ? () {}
              : () {
                  if (widget.onSubmit != null) {
                    widget.onSubmit!(emailController.text.trim(), passwordController.text.trim());
                  } else if (widget.onLogin != null) {
                    widget.onLogin!();
                  }
                },
        ),
      ],
    );
  }
}
