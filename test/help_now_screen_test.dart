import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/help/help_now_screen.dart';
import 'package:mental_health_helpline/services/location_service.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService(this.result);

  final DeviceLocation? result;
  int calls = 0;
  int lastKnownCalls = 0;

  @override
  Future<DeviceLocation?> currentLocation() async {
    calls++;
    return result;
  }

  @override
  Future<DeviceLocation?> lastKnownLocation() async {
    lastKnownCalls++;
    return null;
  }
}

class _FakeOpener {
  final List<Uri> opened = <Uri>[];
  bool result = true;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

Future<TrustedContactsStore> _makeStore({
  List<List<String>> contacts = const <List<String>>[],
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final TrustedContactsStore store = TrustedContactsStore(prefs)..load();
  for (final List<String> contact in contacts) {
    await store.add(name: contact[0], phone: contact[1]);
  }
  return store;
}

Future<void> _pumpHelpNow(
  WidgetTester tester, {
  required TrustedContactsStore store,
  required _FakeLocationService location,
  required _FakeOpener opener,
  VoidCallback? onOpenSettings,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: HelpNowScreen(
        contactsStore: store,
        locationService: location,
        openExternally: opener.call,
        onOpenSettings: onOpenSettings ?? () {},
      ),
    ),
  );
}

Future<void> _letSnackBarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

String _smsBody(Uri uri) =>
    Uri.decodeComponent(uri.query.substring('body='.length));

void main() {
  testWidgets('calm, short offline wording and counsellor review note', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    await _pumpHelpNow(
      tester,
      store: store,
      location: _FakeLocationService(null),
      opener: _FakeOpener(),
    );

    expect(find.text('I need help now'), findsOneWidget);
    expect(find.text('Take one slow breath. You are not alone.'), findsOneWidget);
    expect(find.textContaining('Works offline, without login'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Wording pending counsellor review.'),
      300,
    );
    expect(find.text('Wording pending counsellor review.'), findsOneWidget);
    expect(find.textContaining('not therapy'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('14416 and 112 open the dialer only', (WidgetTester tester) async {
    final TrustedContactsStore store = await _makeStore();
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelpNow(
      tester,
      store: store,
      location: _FakeLocationService(null),
      opener: opener,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Call 14416'));
    await tester.pumpAndSettle();
    expect(opener.opened.last, Uri.parse('tel:14416'));

    await tester.tap(find.widgetWithText(FilledButton, 'Call 112'));
    await tester.pumpAndSettle();
    expect(opener.opened.last, Uri.parse('tel:112'));
    expect(opener.opened.every((Uri uri) => uri.scheme == 'tel'), isTrue);
  });

  testWidgets('saved trusted contacts get large dialer-only buttons', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '98765 43210'],
        <String>['Ravi', '+91 98123 45678'],
      ],
    );
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelpNow(
      tester,
      store: store,
      location: _FakeLocationService(null),
      opener: opener,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Call Amma'));
    await tester.pumpAndSettle();
    expect(opener.opened.last, Uri.parse('tel:9876543210'));

    await tester.tap(find.widgetWithText(FilledButton, 'Call Ravi'));
    await tester.pumpAndSettle();
    expect(opener.opened.last, Uri.parse('tel:+919812345678'));
    expect(opener.opened.every((Uri uri) => uri.scheme == 'tel'), isTrue);
  });

  testWidgets('no trusted contact: honest note and Add contact goes to Settings', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    final _FakeOpener opener = _FakeOpener();
    bool openedSettings = false;
    await _pumpHelpNow(
      tester,
      store: store,
      location: _FakeLocationService(null),
      opener: opener,
      onOpenSettings: () => openedSettings = true,
    );

    expect(find.text('No trusted contact saved yet.'), findsOneWidget);
    await tester.tap(find.text('Add trusted contact'));
    await tester.pumpAndSettle();

    expect(openedSettings, isTrue);
    expect(opener.opened, isEmpty);
  });

  testWidgets('SOS runs the countdown then opens a pre-filled SMS', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(
        latitude: 12.971599,
        longitude: 77.594566,
        accuracy: 12,
      ),
    );
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelpNow(
      tester,
      store: store,
      location: location,
      opener: opener,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'SOS with location'));
    await tester.pump();
    expect(find.text('Sending SOS in'), findsOneWidget);
    expect(location.calls, 0);

    for (int second = 0; second < 5; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();

    expect(location.calls, 1);
    expect(find.text('Share your SOS'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Share on WhatsApp'),
      findsOneWidget,
    );

    final Finder sms = find.widgetWithText(
      FilledButton,
      'Open SMS to all contacts',
    );
    await tester.ensureVisible(sms);
    await tester.tap(sms);
    await tester.pumpAndSettle();

    expect(opener.opened.length, 1);
    final Uri uri = opener.opened.single;
    expect(uri.scheme, 'sms');
    expect(uri.path, '9876543210');
    expect(uri.query, isNot(contains('+')));
    final String body = _smsBody(uri);
    expect(body, contains('accurate to about 12 m'));
    expect(body, contains('12.971599'));
    expect(body, contains('https://maps.google.com/?q=12.971599,77.594566'));
    await _letSnackBarGo(tester);
  });

  testWidgets('SOS countdown can be cancelled', (WidgetTester tester) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(latitude: 12.971599, longitude: 77.594566),
    );
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelpNow(
      tester,
      store: store,
      location: location,
      opener: opener,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'SOS with location'));
    await tester.pump();
    await tester.tap(find.text('Cancel SOS'));
    await tester.pumpAndSettle();

    expect(location.calls, 0);
    expect(location.lastKnownCalls, 0);
    expect(opener.opened, isEmpty);
  });

  testWidgets('dialer failure shows a friendly fallback message', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    final _FakeOpener opener = _FakeOpener()..result = false;
    await _pumpHelpNow(
      tester,
      store: store,
      location: _FakeLocationService(null),
      opener: opener,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Call 14416'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Please dial 14416 manually.'),
      findsOneWidget,
    );
    await _letSnackBarGo(tester);
  });
}
