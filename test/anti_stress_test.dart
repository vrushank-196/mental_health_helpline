import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/data/external_app_links.dart';
import 'package:mental_health_helpline/screens/tools/anti_stress_screen.dart';
import 'package:mental_health_helpline/screens/tools/tools_screen.dart';
import 'package:mental_health_helpline/services/math_stats_store.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

class _FakeOpener {
  final List<Uri> opened = <Uri>[];
  bool result = true;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

Future<MathStatsStore> _statsStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return MathStatsStore(await SharedPreferences.getInstance())..load();
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: child),
  );
}

/// The spinner has a repeating animation, so pumpAndSettle never settles.
Future<void> _pumpSpinnerTab(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  testWidgets('Tools tab opens the anti-stress toys', (WidgetTester tester) async {
    await _pump(tester, ToolsScreen(mathStatsStore: await _statsStore()));

    final Finder card = find.widgetWithText(ListTile, 'Anti-stress toys');
    await tester.scrollUntilVisible(card, 300);
    await tester.scrollUntilVisible(card, 300);
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.text('Anti-stress toys'), findsWidgets);
    expect(find.text('Bubbles'), findsOneWidget);
    expect(find.text('Switches'), findsOneWidget);
    expect(find.text('Spinner'), findsOneWidget);
    expect(find.text('Draw'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('bubble pop counts pops and resets', (WidgetTester tester) async {
    final _FakeOpener opener = _FakeOpener();
    await _pump(tester, AntiStressScreen(openExternally: opener.call));

    expect(find.text('Tap the bubbles. Popped: 0 of 20'), findsOneWidget);
    await tester.tap(find.byKey(const Key('bubble_0')));
    await tester.pump();
    expect(find.text('Tap the bubbles. Popped: 1 of 20'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reset bubbles'));
    await tester.pump();
    expect(find.text('Tap the bubbles. Popped: 0 of 20'), findsOneWidget);
  });

  testWidgets('fidget switches flip on and off', (WidgetTester tester) async {
    final _FakeOpener opener = _FakeOpener();
    await _pump(tester, AntiStressScreen(openExternally: opener.call));

    await tester.tap(find.text('Switches'));
    await tester.pumpAndSettle();

    expect(find.text('Switch 1'), findsOneWidget);
    await tester.tap(find.text('Switch 1'));
    await tester.pump();
    expect(find.text('On'), findsOneWidget);
  });

  testWidgets('spinner and drawing pad work offline', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pump(tester, AntiStressScreen(openExternally: opener.call));

    await tester.tap(find.text('Spinner'));
    await _pumpSpinnerTab(tester);
    expect(find.widgetWithText(FilledButton, 'Stop'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await tester.pump();
    expect(find.widgetWithText(FilledButton, 'Spin'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Change speed'));
    await tester.pump();

    await tester.tap(find.text('Draw'));
    await tester.pumpAndSettle();
    expect(find.text('Draw with your finger. Nothing is saved.'), findsOneWidget);
    final Finder pad = find.byType(CustomPaint).last;
    await tester.dragFrom(tester.getCenter(pad), const Offset(30, 20));
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Clear drawing'));
    await tester.pump();
    expect(opener.opened, isEmpty);
  });

  testWidgets('external Play Store link notes ads and opens Google Play', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pump(tester, AntiStressScreen(openExternally: opener.call));

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.textContaining('It has ads'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Open Google Play'));
    await tester.pumpAndSettle();

    expect(opener.opened, <Uri>[Uri.parse(antistressPlayStoreUrl)]);
    expect(opener.opened.single.host, 'play.google.com');
  });

  testWidgets('Play Store link failure shows a friendly message', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener()..result = false;
    await _pump(tester, AntiStressScreen(openExternally: opener.call));

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Open Google Play'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Search for Antistress by JindoBlu manually'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
