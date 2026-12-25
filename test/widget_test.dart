import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mental_health_helpline/app.dart';

void main() {
  testWidgets('Home shows the urgent help button and five tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentalHealthApp());

    expect(find.text('I need help now'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final String label in <String>[
      'Home',
      'Help',
      'Tools',
      'Learn',
      'Settings',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Tapping the Help tab opens the Help screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentalHealthApp());

    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();

    expect(find.text('Helplines'), findsOneWidget);
    expect(find.textContaining('Tele-MANAS'), findsOneWidget);
  });

  testWidgets('Helplines shortcut on Home opens the Help tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentalHealthApp());

    await tester.tap(find.text('Helplines'));
    await tester.pumpAndSettle();

    expect(find.text('Safety plan'), findsOneWidget);
  });

  testWidgets('Urgent help button explains that the screen is coming soon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentalHealthApp());

    await tester.tap(find.text('I need help now'));
    await tester.pump();

    expect(find.textContaining('Step 3'), findsOneWidget);
  });
}
