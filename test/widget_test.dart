import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/app.dart';
import 'package:mental_health_helpline/services/location_service.dart';
import 'package:mental_health_helpline/services/math_stats_store.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';

/// Finds dialer/SMS links instead of opening real apps.
class _FakeOpener {
  final List<Uri> opened = <Uri>[];

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

class _FakeLocationService implements LocationService {
  int calls = 0;

  @override
  Future<DeviceLocation?> currentLocation() async {
    calls++;
    return null;
  }

  @override
  Future<DeviceLocation?> lastKnownLocation() async {
    return null;
  }
}

Future<SharedPreferences> _emptyPrefs() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return SharedPreferences.getInstance();
}

Future<MentalHealthApp> _buildApp() async {
  final SharedPreferences prefs = await _emptyPrefs();
  return MentalHealthApp(
    contactsStore: TrustedContactsStore(prefs)..load(),
    mathStatsStore: MathStatsStore(prefs)..load(),
    locationService: _FakeLocationService(),
    openExternally: _FakeOpener().call,
  );
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(await _buildApp());
}

void main() {
  testWidgets('Home shows the urgent help button and five tabs', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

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
    await _pumpApp(tester);

    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();

    expect(find.text('SOS with location'), findsOneWidget);
    expect(find.text('Start SOS'), findsOneWidget);
  });

  testWidgets('Helplines shortcut on Home opens the Help tab', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Helplines'));
    await tester.pumpAndSettle();

    expect(find.text('Start SOS'), findsOneWidget);
  });

  testWidgets('Urgent help button opens the calm help screen in one tap', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('I need help now'));
    await tester.pumpAndSettle();

    expect(find.text('Take one slow breath. You are not alone.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Call 14416'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Call 112'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'SOS with location'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Wording pending counsellor review.'),
      300,
    );
    expect(find.text('Wording pending counsellor review.'), findsOneWidget);
  });

  testWidgets('contact added in Settings is used by SOS on the Help tab', (
    WidgetTester tester,
  ) async {
    final SharedPreferences prefs = await _emptyPrefs();
    final TrustedContactsStore store = TrustedContactsStore(prefs)..load();
    final _FakeLocationService location = _FakeLocationService();
    await tester.pumpWidget(
      MentalHealthApp(
        contactsStore: store,
        mathStatsStore: MathStatsStore(prefs)..load(),
        locationService: location,
        openExternally: _FakeOpener().call,
      ),
    );

    // Add a trusted contact in Settings.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add trusted contact'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Amma');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(store.contacts.length, 1);

    // Help tab now knows about the contact and starts the countdown.
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start SOS'));
    await tester.pump();

    expect(find.text('Sending SOS in'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(location.calls, 0);

    await tester.tap(find.text('Cancel SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Sending SOS in'), findsNothing);
  });
}
