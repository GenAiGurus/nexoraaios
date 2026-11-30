import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:nexora/widgets/bot_animator.dart';

void main() {
  // Helper to build a BotAnimator with given parameters.
  Future<void> pumpBot(WidgetTester tester, BotState state, {bool isNova = true}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BotAnimator(
            assetPath: isNova ? 'assets/bots/blue_bot.png' : 'assets/bots/pink_bot.png',
            state: state,
            isNova: isNova,
          ),
        ),
      ),
    );
    // Let the animation start.
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('BotAnimator widget tests', () {
    testWidgets('renders Nova idle state without error', (WidgetTester tester) async {
      await pumpBot(tester, BotState.idle, isNova: true);
      expect(find.byType(BotAnimator), findsOneWidget);
    });

    testWidgets('renders Pinky idle state without error', (WidgetTester tester) async {
      await pumpBot(tester, BotState.idle, isNova: false);
      expect(find.byType(BotAnimator), findsOneWidget);
    });

    // Test each state for both bots.
    for (var state in BotState.values) {
      testWidgets('Nova state ${state.name}', (WidgetTester tester) async {
        await pumpBot(tester, state, isNova: true);
        expect(find.byType(BotAnimator), findsOneWidget);
      });
      testWidgets('Pinky state ${state.name}', (WidgetTester tester) async {
        await pumpBot(tester, state, isNova: false);
        expect(find.byType(BotAnimator), findsOneWidget);
      });
    }

    testWidgets('controller disposes on widget removal', (WidgetTester tester) async {
      await pumpBot(tester, BotState.idle);
      // Remove widget
      await tester.pumpWidget(const SizedBox.shrink());
      // No exceptions should be thrown during disposal.
      expect(tester.takeException(), isNull);
    });
  });
}
