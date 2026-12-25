import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/tools/mental_math_screen.dart';
import 'package:mental_health_helpline/screens/tools/tools_screen.dart';
import 'package:mental_health_helpline/services/math_stats_store.dart';
import 'package:mental_health_helpline/services/mental_math.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

Future<MathStatsStore> _statsStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return MathStatsStore(await SharedPreferences.getInstance())..load();
}

int _answerFor(String prompt) {
  final Match? match = RegExp(r'^(\d+) ([+\-x]) (\d+)$').firstMatch(prompt);
  if (match == null) {
    fail('Unexpected question prompt: $prompt');
  }
  final int a = int.parse(match.group(1)!);
  final String op = match.group(2)!;
  final int b = int.parse(match.group(3)!);
  return switch (op) {
    '+' => a + b,
    '-' => a - b,
    'x' => a * b,
    _ => fail('Unknown operator: $op'),
  };
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: child),
  );
}

void main() {
  group('mental math questions', () {
    test('all levels produce solvable whole-number answers', () {
      final Random random = Random(7);
      for (final MathLevel level in MathLevel.values) {
        for (final MathQuestion q in makeRound(level, count: 50, random: random)) {
          expect(q.prompt, matches(r'^\d+ [+\-x] \d+$'));
          expect(q.answer, greaterThanOrEqualTo(0));
          expect(isCorrectAnswer(q, '${q.answer}'), isTrue);
          expect(isCorrectAnswer(q, ' ${q.answer} '), isTrue);
          expect(isCorrectAnswer(q, '${q.answer + 1}'), isFalse);
        }
      }
    });

    test('easy uses only addition and subtraction up to 10', () {
      final Random random = Random(3);
      for (final MathQuestion q in makeRound(
        MathLevel.easy,
        count: 50,
        random: random,
      )) {
        expect(q.prompt, isNot(contains('x')));
        final Iterable<int> numbers =
            RegExp(r'\d+').allMatches(q.prompt).map((Match m) => int.parse(m.group(0)!));
        expect(numbers.every((int n) => n <= 10), isTrue);
      }
    });
  });

  group('MathStatsStore', () {
    test('keeps private best score and streak on this phone', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final MathStatsStore store = MathStatsStore(prefs)..load();

      await store.recordRound(5);
      expect(store.bestScore, 5);
      expect(store.streak, 0);

      for (int i = 0; i < MathStatsStore.streakTarget; i++) {
        await store.recordRound(8);
      }
      expect(store.bestScore, 8);
      expect(store.streak, MathStatsStore.streakTarget);
      expect(store.bestStreak, MathStatsStore.streakTarget);

      await store.recordRound(2);
      expect(store.streak, 0);
      expect(store.bestStreak, MathStatsStore.streakTarget);
      expect(store.bestScore, 8);

      final MathStatsStore reloaded = MathStatsStore(prefs)..load();
      expect(reloaded.bestScore, 8);
      expect(reloaded.bestStreak, MathStatsStore.streakTarget);
    });
  });

  testWidgets('Tools tab opens mental math', (WidgetTester tester) async {
    await _pump(tester, ToolsScreen(mathStatsStore: await _statsStore()));

    await tester.tap(find.widgetWithText(ListTile, 'Mental math'));
    await tester.pumpAndSettle();

    expect(find.text('Mental math'), findsOneWidget);
    expect(find.text('Start round'), findsOneWidget);
  });

  testWidgets('a full round scores answers and saves a private streak', (
    WidgetTester tester,
  ) async {
    final MathStatsStore store = await _statsStore();
    await _pump(tester, MentalMathScreen(statsStore: store, random: Random(42)));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Hard'));
    await tester.pump();
    expect(find.textContaining('Two-digit sums'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Start round'));
    await tester.pump();

    for (int i = 0; i < 10; i++) {
      final String prompt = tester.widget<Text>(
        find.byWidgetPredicate(
          (Widget w) =>
              w is Text && RegExp(r'^\d+ [+\-x] \d+$').hasMatch(w.data ?? ''),
        ),
      ).data!;
      await tester.enterText(find.byType(TextField), '${_answerFor(prompt)}');
      await tester.tap(find.widgetWithText(FilledButton, 'Check answer'));
      await tester.pump();
      expect(find.text('Correct.'), findsOneWidget);
      await tester.tap(find.widgetWithText(
        FilledButton,
        i == 9 ? 'See result' : 'Next question',
      ));
      await tester.pumpAndSettle();
    }

    expect(find.text('You got 10 out of 10.'), findsOneWidget);
    expect(find.text('Best score: 10'), findsOneWidget);
    expect(find.text('Current streak: 1'), findsOneWidget);
    expect(store.bestScore, 10);
    expect(store.streak, 1);
  });

  testWidgets('timed mode moves on when time runs out', (
    WidgetTester tester,
  ) async {
    final MathStatsStore store = await _statsStore();
    await _pump(
      tester,
      MentalMathScreen(
        statsStore: store,
        random: Random(1),
        secondsPerQuestion: 1,
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Start round'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('The answer was'), findsOneWidget);
  });
}
