import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/tools/breathing_screen.dart';
import 'package:mental_health_helpline/screens/tools/grounding_screen.dart';
import 'package:mental_health_helpline/screens/tools/tools_screen.dart';
import 'package:mental_health_helpline/services/math_stats_store.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: child),
  );
}

Future<MathStatsStore> _statsStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return MathStatsStore(await SharedPreferences.getInstance())..load();
}

void main() {
  testWidgets('Tools tab opens breathing and grounding offline', (
    WidgetTester tester,
  ) async {
    await _pump(tester, ToolsScreen(mathStatsStore: await _statsStore()));

    await tester.tap(find.widgetWithText(ListTile, 'Breathing and grounding'));
    await tester.pumpAndSettle();
    expect(find.text('Breathing'), findsOneWidget);
    expect(find.text('Ready when you are'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Grounding (5-4-3-2-1)'));
    await tester.pumpAndSettle();
    expect(find.text('Grounding'), findsOneWidget);
    expect(find.text('Step 1 of 5'), findsOneWidget);
  });

  testWidgets('breathing guides through phases and can pause or reset', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const BreathingScreen());

    expect(find.text('Slow breathing'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pump();
    expect(find.text('Breathe in'), findsOneWidget);

    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Hold'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Pause'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Reset'));
    await tester.pump();
    expect(find.text('Ready when you are'), findsOneWidget);
    expect(find.text('Rounds finished: 0'), findsOneWidget);
  });

  testWidgets('grounding walks through the five senses', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const GroundingScreen(secondsPerStep: 2));

    expect(find.text('Step 1 of 5'), findsOneWidget);
    expect(find.text('See'), findsOneWidget);
    expect(find.text('Name 5 things you can see.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pump();
    for (int i = 0; i < 2; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Step 2 of 5'), findsOneWidget);
    expect(find.text('Feel'), findsOneWidget);

    for (int step = 0; step < 4; step++) {
      await tester.tap(find.widgetWithText(OutlinedButton, 'Next'));
      await tester.pump();
    }
    expect(find.text('Well done. Take your time.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Start again'));
    await tester.pump();
    expect(find.text('Step 1 of 5'), findsOneWidget);
  });
}
