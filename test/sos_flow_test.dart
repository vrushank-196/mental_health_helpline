import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/screens/help/help_screen.dart';
import 'package:mental_health_helpline/services/location_service.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';
import 'package:mental_health_helpline/theme/app_theme.dart';

/// A fake location source. Never touches real GPS or permissions.
class _FakeLocationService implements LocationService {
  _FakeLocationService(this.result, {this.lastKnownResult});

  final DeviceLocation? result;
  final DeviceLocation? lastKnownResult;
  bool shouldThrow = false;
  bool lastKnownShouldThrow = false;
  int calls = 0;
  int lastKnownCalls = 0;

  @override
  Future<DeviceLocation?> currentLocation() async {
    calls++;
    if (shouldThrow) {
      throw Exception('Location failed');
    }
    return result;
  }

  @override
  Future<DeviceLocation?> lastKnownLocation() async {
    lastKnownCalls++;
    if (lastKnownShouldThrow) {
      throw Exception('Last known location failed');
    }
    return lastKnownResult;
  }
}

/// Records links instead of opening real apps.
class _FakeOpener {
  final List<Uri> opened = <Uri>[];
  bool result = true;
  bool whatsAppResult = true;
  bool whatsAppThrows = false;

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    if (uri.host == 'wa.me') {
      if (whatsAppThrows) {
        throw Exception('WhatsApp failed');
      }
      return whatsAppResult;
    }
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

Future<void> _pumpHelp(
  WidgetTester tester, {
  required TrustedContactsStore store,
  required _FakeLocationService location,
  required _FakeOpener opener,
  VoidCallback? onOpenSettings,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: HelpScreen(
        contactsStore: store,
        locationService: location,
        openExternally: opener.call,
        onOpenSettings: onOpenSettings ?? () {},
      ),
    ),
  );
}

Future<void> _tapStartSos(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Start SOS'));
  await tester.tap(find.text('Start SOS'));
  await tester.pump();
}

/// Lets the whole 5-second countdown finish and the flow settle.
Future<void> _letCountdownFinish(WidgetTester tester) async {
  for (int second = 0; second < 5; second++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

/// Lets any SnackBar finish so no timers are left at the end of a test.
Future<void> _letSnackBarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// Reads the SMS body from our own '%20' encoding (never '+').
String _smsBody(Uri uri) =>
    Uri.decodeComponent(uri.query.substring('body='.length));

/// Picks the main SMS action in the post-countdown share dialog.
Future<void> _tapOpenSms(WidgetTester tester) async {
  final Finder button = find.widgetWithText(
    FilledButton,
    'Open SMS to all contacts',
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no contacts: explains, never asks location, offers Call 112', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    final _FakeLocationService location = _FakeLocationService(null);
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await tester.pumpAndSettle();

    expect(find.text('No trusted contacts yet'), findsOneWidget);
    expect(find.textContaining('call 112'), findsOneWidget);
    expect(location.calls, 0);
    expect(opener.opened, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Call 112'));
    await tester.pumpAndSettle();

    expect(opener.opened, <Uri>[Uri.parse('tel:112')]);
    expect(location.calls, 0);
  });

  testWidgets('no contacts: Add contact switches to Settings', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore();
    final _FakeLocationService location = _FakeLocationService(null);
    final _FakeOpener opener = _FakeOpener();
    bool openedSettings = false;
    await _pumpHelp(
      tester,
      store: store,
      location: location,
      opener: opener,
      onOpenSettings: () => openedSettings = true,
    );

    await _tapStartSos(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Add contact'));
    await tester.pumpAndSettle();

    expect(openedSettings, isTrue);
    expect(opener.opened, isEmpty);
    expect(location.calls, 0);
  });

  testWidgets('countdown can be cancelled: nothing is located or opened', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(latitude: 12.971599, longitude: 77.594566),
    );
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    expect(find.text('Sending SOS in'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(location.calls, 0);
    expect(opener.opened, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('Cancel SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Sending SOS in'), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    expect(location.calls, 0);
    expect(opener.opened, isEmpty);
  });

  testWidgets(
    'full SOS: 5s countdown, then SMS to all contacts with coords and map link',
    (WidgetTester tester) async {
      final TrustedContactsStore store = await _makeStore(
        contacts: <List<String>>[
          <String>['Amma', '98765 43210'],
          <String>['Ravi', '+91 98123 45678'],
        ],
      );
      final _FakeLocationService location = _FakeLocationService(
        const DeviceLocation(
          latitude: 12.971599,
          longitude: 77.594566,
          accuracy: 15,
        ),
      );
      final _FakeOpener opener = _FakeOpener();
      await _pumpHelp(tester, store: store, location: location, opener: opener);

      await _tapStartSos(tester);

      // Count down 5, 4, 3, 2, 1. Location is NOT requested yet.
      for (int remaining = 5; remaining >= 1; remaining--) {
        expect(find.text('$remaining'), findsOneWidget);
        if (remaining == 1) {
          break;
        }
        await tester.pump(const Duration(seconds: 1));
      }
      expect(location.calls, 0);
      expect(opener.opened, isEmpty);

      // Last second passes: location is fetched, then the SMS app is opened.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(location.calls, 1);
      expect(location.lastKnownCalls, 0);
      expect(find.text('Share your SOS'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Open SMS to all contacts'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(OutlinedButton, 'Share on WhatsApp'),
        findsOneWidget,
      );

      await _tapOpenSms(tester);
      expect(opener.opened.length, 1);

      final Uri uri = opener.opened.single;
      expect(uri.scheme, 'sms');

      // All trusted contacts are recipients.
      final List<String> recipients = uri.path.split(',');
      expect(recipients, <String>['9876543210', '+919812345678']);

      // Spaces are '%20' in the raw link, not '+' (which some SMS apps show).
      expect(uri.query, contains('%20'));
      expect(uri.query, isNot(contains('+')));
      final String body = _smsBody(uri);
      expect(body, contains('SOS: I need help right now.'));
      expect(body, contains('accurate to about 15 m'));
      expect(body, contains('12.971599'));
      expect(body, contains('77.594566'));
      expect(
        body,
        contains('https://maps.google.com/?q=12.971599,77.594566'),
      );

      // The app tells the user to press send themselves.
      expect(find.textContaining('Press send'), findsOneWidget);
      await _letSnackBarGo(tester);
    },
  );

  testWidgets(
    'location unavailable: SMS still opens and says location could not be found',
    (WidgetTester tester) async {
      final TrustedContactsStore store = await _makeStore(
        contacts: <List<String>>[
          <String>['Amma', '9876543210'],
        ],
      );
      final _FakeLocationService location = _FakeLocationService(null);
      final _FakeOpener opener = _FakeOpener();
      await _pumpHelp(tester, store: store, location: location, opener: opener);

      await _tapStartSos(tester);
      await _letCountdownFinish(tester);
      await _tapOpenSms(tester);

      expect(location.calls, 1);
      expect(opener.opened.length, 1);

      final Uri uri = opener.opened.single;
      expect(uri.scheme, 'sms');
      expect(uri.path, '9876543210');

      final String body = _smsBody(uri);
      expect(body, contains('I need help'));
      expect(body, contains('location could not be found'));
      expect(body, isNot(contains('maps.google.com')));
      expect(location.lastKnownCalls, 1);
      await _letSnackBarGo(tester);
    },
  );

  testWidgets(
    'fresh location fails: uses last known location and says how old it is',
    (WidgetTester tester) async {
      final TrustedContactsStore store = await _makeStore(
        contacts: <List<String>>[
          <String>['Amma', '9876543210'],
        ],
      );
      final DateTime twelveMinutesAgo =
          DateTime.now().subtract(const Duration(minutes: 12));
      final _FakeLocationService location = _FakeLocationService(
        null,
        lastKnownResult: DeviceLocation(
          latitude: 12.971599,
          longitude: 77.594566,
          recordedAt: twelveMinutesAgo,
        ),
      );
      final _FakeOpener opener = _FakeOpener();
      await _pumpHelp(tester, store: store, location: location, opener: opener);

      await _tapStartSos(tester);
      await _letCountdownFinish(tester);
      await _tapOpenSms(tester);

      expect(location.calls, 1);
      expect(location.lastKnownCalls, 1);
      expect(opener.opened.length, 1);

      final String body = _smsBody(opener.opened.single);
      expect(body, contains('Last known location'));
      expect(body, contains('approximate'));
      expect(body, contains('about 12 minutes old'));
      expect(body, isNot(contains('accurate to about')));
      expect(body, contains('you may have moved since'));
      expect(body, contains('https://maps.google.com/?q=12.971599,77.594566'));
      expect(body, isNot(contains('location could not be found')));
      await _letSnackBarGo(tester);
    },
  );

  testWidgets('location errors are treated as location unavailable', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(null)
      ..shouldThrow = true;
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await _letCountdownFinish(tester);
    await _tapOpenSms(tester);

    expect(location.calls, 1);
    expect(location.lastKnownCalls, 1);
    expect(opener.opened.length, 1);
    expect(
      _smsBody(opener.opened.single),
      contains('location could not be found'),
    );
    await _letSnackBarGo(tester);
  });

  testWidgets('if the SMS app cannot open, shows the message and Call 112', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(latitude: 12.971599, longitude: 77.594566),
    );
    final _FakeOpener opener = _FakeOpener()..result = false;
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await _letCountdownFinish(tester);
    await _tapOpenSms(tester);

    expect(find.text('Could not open your SMS app'), findsOneWidget);
    expect(find.textContaining('12.971599'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Call 112'));
    await tester.pumpAndSettle();

    expect(opener.opened.last, Uri.parse('tel:112'));
  });

  testWidgets('Share on WhatsApp uses the chosen contact and the same message', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
        <String>['Ravi', '+91 98123 45678'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(
        latitude: 12.971599,
        longitude: 77.594566,
        accuracy: 15,
      ),
    );
    final _FakeOpener opener = _FakeOpener();
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await _letCountdownFinish(tester);

    // Choose the second contact for WhatsApp.
    await tester.tap(find.text('Ravi'));
    await tester.pump();
    final Finder button = find.widgetWithText(
      OutlinedButton,
      'Share on WhatsApp',
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(opener.opened.length, 1);
    final Uri uri = opener.opened.single;
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/919812345678');
    expect(uri.toString(), isNot(contains('+')));
    expect(uri.query, startsWith('text='));
    expect(uri.query, contains('%20'));

    final String body = Uri.decodeComponent(uri.query.substring('text='.length));
    expect(body, contains('SOS: I need help right now.'));
    expect(body, contains('accurate to about 15 m'));
    expect(body, contains('12.971599'));
    expect(
      body,
      contains('https://maps.google.com/?q=12.971599,77.594566'),
    );
    await _letSnackBarGo(tester);
  });

  testWidgets('if WhatsApp cannot open, the SMS option stays available', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(latitude: 12.971599, longitude: 77.594566),
    );
    final _FakeOpener opener = _FakeOpener()..whatsAppResult = false;
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await _letCountdownFinish(tester);

    final Finder whatsApp = find.widgetWithText(
      OutlinedButton,
      'Share on WhatsApp',
    );
    await tester.ensureVisible(whatsApp);
    await tester.tap(whatsApp);
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not open WhatsApp'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Open SMS to all contacts'),
      findsOneWidget,
    );

    await _tapOpenSms(tester);
    expect(opener.opened.last.scheme, 'sms');
    expect(_smsBody(opener.opened.last), contains('I need help'));
    await _letSnackBarGo(tester);
  });

  testWidgets('if opening WhatsApp throws, SMS is still available', (
    WidgetTester tester,
  ) async {
    final TrustedContactsStore store = await _makeStore(
      contacts: <List<String>>[
        <String>['Amma', '9876543210'],
      ],
    );
    final _FakeLocationService location = _FakeLocationService(
      const DeviceLocation(latitude: 12.971599, longitude: 77.594566),
    );
    final _FakeOpener opener = _FakeOpener()..whatsAppThrows = true;
    await _pumpHelp(tester, store: store, location: location, opener: opener);

    await _tapStartSos(tester);
    await _letCountdownFinish(tester);

    final Finder whatsApp = find.widgetWithText(
      OutlinedButton,
      'Share on WhatsApp',
    );
    await tester.ensureVisible(whatsApp);
    await tester.tap(whatsApp);
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not open WhatsApp'), findsOneWidget);
    await _tapOpenSms(tester);
    expect(opener.opened.last.scheme, 'sms');
    await _letSnackBarGo(tester);
  });
}
