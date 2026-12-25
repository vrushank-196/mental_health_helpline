import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/settings/settings_screen.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

Future<TrustedContactsStore> _makeStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return TrustedContactsStore(prefs)..load();
}

Future<void> _pumpSettings(
  WidgetTester tester,
  TrustedContactsStore store,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: SettingsScreen(contactsStore: store),
    ),
  );
}

Finder _inDialog(String text) {
  return find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text(text),
  );
}

Finder _dialogField(int index) {
  return find
      .descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      )
      .at(index);
}

Finder _buttonWithText<T extends Widget>(String text) {
  return find.ancestor(
    of: find.text(text),
    matching: find.byWidgetPredicate((Widget widget) => widget is T),
  );
}

void main() {
  testWidgets('empty state explains what trusted contacts are for', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await _pumpSettings(tester, store);

    expect(find.text('Trusted contacts'), findsOneWidget);
    expect(find.textContaining('No trusted contacts yet'), findsOneWidget);
    expect(find.textContaining('Saved only on this phone'), findsOneWidget);
    expect(find.text('Add trusted contact'), findsOneWidget);
  });

  testWidgets('adds a trusted contact through the form', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await _pumpSettings(tester, store);

    await tester.tap(find.text('Add trusted contact'));
    await tester.pumpAndSettle();
    expect(_inDialog('Add trusted contact'), findsOneWidget);

    await tester.enterText(_dialogField(0), 'Amma');
    await tester.enterText(_dialogField(1), '98765 43210');
    await tester.tap(_buttonWithText<FilledButton>('Save'));
    await tester.pumpAndSettle();

    expect(store.contacts.length, 1);
    expect(store.contacts.single.name, 'Amma');
    expect(store.contacts.single.phone, '9876543210');
    expect(find.text('Amma'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.textContaining('No trusted contacts yet'), findsNothing);
  });

  testWidgets('form shows friendly errors for empty or invalid input', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await _pumpSettings(tester, store);

    await tester.tap(find.text('Add trusted contact'));
    await tester.pumpAndSettle();

    await tester.tap(_buttonWithText<FilledButton>('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a phone number.'), findsOneWidget);
    expect(store.contacts, isEmpty);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(_dialogField(0), 'Amma');
    await tester.enterText(_dialogField(1), '12345');
    await tester.tap(_buttonWithText<FilledButton>('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Enter 10 to 15 digits'), findsOneWidget);
    expect(store.contacts, isEmpty);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('edits an existing trusted contact', (WidgetTester tester) async {
    final TrustedContactsStore store = await _makeStore();
    await store.add(name: 'Amma', phone: '9876543210');
    await _pumpSettings(tester, store);

    await tester.tap(find.byTooltip('Edit Amma'));
    await tester.pumpAndSettle();
    expect(_inDialog('Edit trusted contact'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Amma'), findsOneWidget);

    await tester.enterText(_dialogField(0), 'Amma M');
    await tester.enterText(_dialogField(1), '+91 90000 11112');
    await tester.tap(_buttonWithText<FilledButton>('Save changes'));
    await tester.pumpAndSettle();

    expect(store.contacts.length, 1);
    expect(store.contacts.single.name, 'Amma M');
    expect(store.contacts.single.phone, '+919000011112');
    expect(find.text('Amma M'), findsOneWidget);
    expect(find.text('+919000011112'), findsOneWidget);
    expect(find.text('Amma'), findsNothing);
  });

  testWidgets('deletes a trusted contact after confirming', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await store.add(name: 'Amma', phone: '9876543210');
    await store.add(name: 'Ravi', phone: '9876500002');
    await _pumpSettings(tester, store);

    await tester.tap(find.byTooltip('Delete Amma'));
    await tester.pumpAndSettle();
    expect(find.text('Remove trusted contact?'), findsOneWidget);

    await tester.tap(_buttonWithText<FilledButton>('Remove'));
    await tester.pumpAndSettle();

    expect(store.contacts.map((c) => c.name), <String>['Ravi']);
    expect(find.text('Amma'), findsNothing);
    expect(find.text('Ravi'), findsOneWidget);
  });

  testWidgets('cancelling the delete dialog keeps the contact', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await store.add(name: 'Amma', phone: '9876543210');
    await _pumpSettings(tester, store);

    await tester.tap(find.byTooltip('Delete Amma'));
    await tester.pumpAndSettle();
    await tester.tap(_inDialog('Cancel'));
    await tester.pumpAndSettle();

    expect(store.contacts.length, 1);
    expect(find.text('Amma'), findsOneWidget);
  });

  testWidgets('add button is disabled after 3 contacts are saved', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    for (int i = 0; i < 3; i++) {
      await store.add(name: 'Person $i', phone: '987654321$i');
    }
    await _pumpSettings(tester, store);

    final Finder limitText = find.textContaining(
      'Maximum of 3 contacts reached',
    );
    await tester.scrollUntilVisible(limitText, 120);
    await tester.pumpAndSettle();

    expect(limitText, findsOneWidget);
    expect(find.text('Add trusted contact'), findsNothing);

    final FilledButton button = tester.widget<FilledButton>(
      find.ancestor(
        of: limitText,
        matching: find.byWidgetPredicate(
          (Widget widget) => widget is FilledButton,
        ),
      ),
    );
    expect(button.onPressed, isNull);
  });
}
