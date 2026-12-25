import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/help/help_screen.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';

/// Records links instead of opening real apps.
class _FakeOpener {
  final List<Uri> opened = <Uri>[];
  bool result = true;
  bool shouldThrow = false;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    if (shouldThrow) {
      throw Exception('No app can open this link');
    }
    return result;
  }
}

Future<TrustedContactsStore> _emptyStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return TrustedContactsStore(prefs)..load();
}

Future<void> _pumpHelp(WidgetTester tester, _FakeOpener opener) async {
  final TrustedContactsStore store = await _emptyStore();
  await tester.pumpWidget(
    MaterialApp(
      home: HelpScreen(contactsStore: store, openExternally: opener.call),
    ),
  );
}

/// Scrolls the Help list until [finder] is on screen.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 120);
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await _scrollTo(tester, find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the confirmed numbers and a marked placeholder', (
    WidgetTester tester,
  ) async {
    await _pumpHelp(tester, _FakeOpener());

    expect(find.text('Start SOS'), findsOneWidget);

    await _scrollTo(tester, find.text('14416'));
    expect(find.text('14416'), findsOneWidget);

    await _scrollTo(tester, find.text('1-800-891-4416'));
    expect(find.text('1-800-891-4416'), findsOneWidget);

    await _scrollTo(tester, find.text('112'));
    expect(find.text('112'), findsOneWidget);

    await _scrollTo(tester, find.text('College counsellor'));
    expect(find.text('College counsellor'), findsOneWidget);
    expect(find.text('Number to be confirmed'), findsOneWidget);
    expect(find.textContaining('Placeholder'), findsOneWidget);

    await _scrollTo(tester, find.text('Ambulance (108)'));
    expect(find.text('Ambulance (108)'), findsOneWidget);
  });

  testWidgets('tapping 14416 opens the dialer with 14416 filled in', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, opener);

    await _tapText(tester, '14416');

    expect(opener.opened, <Uri>[Uri.parse('tel:14416')]);
  });

  testWidgets('tapping 1-800-891-4416 opens the dialer with digits only', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, opener);

    await _tapText(tester, '1-800-891-4416');

    expect(opener.opened, <Uri>[Uri.parse('tel:18008914416')]);
  });

  testWidgets('tapping 112 opens the dialer with 112', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, opener);

    await _tapText(tester, '112');

    expect(opener.opened, <Uri>[Uri.parse('tel:112')]);
  });

  testWidgets('tapping the college counsellor placeholder does nothing', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, opener);

    await _tapText(tester, 'College counsellor');

    expect(opener.opened, isEmpty);
  });

  testWidgets('tells the user the number if the dialer cannot open', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener()..result = false;
    await _pumpHelp(tester, opener);

    await _tapText(tester, '14416');

    expect(find.textContaining('Please dial 14416 manually'), findsOneWidget);
  });

  testWidgets('also shows the friendly message if opening throws', (
    WidgetTester tester,
  ) async {
    final _FakeOpener opener = _FakeOpener()..shouldThrow = true;
    await _pumpHelp(tester, opener);

    await _tapText(tester, '112');

    expect(find.textContaining('Please dial 112 manually'), findsOneWidget);
  });
}
