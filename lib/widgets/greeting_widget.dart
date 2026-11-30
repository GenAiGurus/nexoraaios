import 'package:flutter/material.dart';

class GreetingWidget extends StatelessWidget {
  const GreetingWidget({super.key});

  String greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return "🌞 Good Morning";
    } else if (hour < 17) {
      return "☀ Good Afternoon";
    } else if (hour < 21) {
      return "🌇 Good Evening";
    } else {
      return "🌙 Good Night";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      greeting(),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 30,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}