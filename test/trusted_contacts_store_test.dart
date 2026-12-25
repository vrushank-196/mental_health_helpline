import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mental_health_helpline/models/trusted_contact.dart';
import 'package:mental_health_helpline/services/trusted_contacts_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late TrustedContactsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    store = TrustedContactsStore(prefs)..load();
  });

  test('starts empty', () {
    expect(store.contacts, isEmpty);
    expect(store.canAddMore, isTrue);
  });

  test('adds up to 3 contacts and refuses a 4th', () async {
    expect(await store.add(name: 'Amma', phone: '9876543210'), isTrue);
    expect(await store.add(name: 'Appa', phone: '9876500001'), isTrue);
    expect(await store.add(name: 'Ravi', phone: '9876500002'), isTrue);

    expect(store.canAddMore, isFalse);
    expect(await store.add(name: 'Fourth', phone: '9876500003'), isFalse);
    expect(store.contacts.length, 3);
    expect(store.contacts.map((TrustedContact c) => c.name), <String>[
      'Amma',
      'Appa',
      'Ravi',
    ]);
  });

  test('cleans the phone number and trims the name when saving', () async {
    await store.add(name: '  Amma  ', phone: '+91 98765 43210');

    expect(store.contacts.single.name, 'Amma');
    expect(store.contacts.single.phone, '+919876543210');
  });

  test('saves contacts on the device and loads them back', () async {
    await store.add(name: 'Amma', phone: '9876543210');

    final TrustedContactsStore reloaded = TrustedContactsStore(prefs)..load();

    expect(reloaded.contacts.length, 1);
    expect(reloaded.contacts.single.name, 'Amma');
    expect(reloaded.contacts.single.phone, '9876543210');
  });

  test('update changes the name and phone of the right contact', () async {
    await store.add(name: 'Amma', phone: '9876543210');
    await store.add(name: 'Ravi', phone: '9876500002');
    final TrustedContact first = store.contacts.first;

    final bool updated = await store.update(
      TrustedContact(id: first.id, name: ' Amma M ', phone: '90000 11112'),
    );

    expect(updated, isTrue);
    expect(store.contacts.first.id, first.id);
    expect(store.contacts.first.name, 'Amma M');
    expect(store.contacts.first.phone, '9000011112');
    expect(store.contacts.last.name, 'Ravi');

    final TrustedContactsStore reloaded = TrustedContactsStore(prefs)..load();
    expect(reloaded.contacts.first.name, 'Amma M');
    expect(reloaded.contacts.first.phone, '9000011112');
  });

  test('update returns false for an unknown id', () async {
    final bool updated = await store.update(
      const TrustedContact(id: 'missing', name: 'X', phone: '9876543210'),
    );

    expect(updated, isFalse);
    expect(store.contacts, isEmpty);
  });

  test('remove deletes only that contact and saves the change', () async {
    await store.add(name: 'Amma', phone: '9876543210');
    await store.add(name: 'Ravi', phone: '9876500002');

    await store.remove(store.contacts.first.id);

    expect(store.contacts.map((TrustedContact c) => c.name), <String>['Ravi']);
    final TrustedContactsStore reloaded = TrustedContactsStore(prefs)..load();
    expect(reloaded.contacts.map((TrustedContact c) => c.name), <String>[
      'Ravi',
    ]);
  });

  test('notifies listeners when contacts change', () async {
    int notifications = 0;
    store.addListener(() => notifications++);

    await store.add(name: 'Amma', phone: '9876543210');
    await store.remove(store.contacts.single.id);

    expect(notifications, greaterThanOrEqualTo(2));
  });

  test('starts clean when saved data is unreadable', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      TrustedContactsStore.storageKey: 'not-json',
    });
    final SharedPreferences badPrefs = await SharedPreferences.getInstance();
    final TrustedContactsStore badStore = TrustedContactsStore(badPrefs)
      ..load();

    expect(badStore.contacts, isEmpty);
  });
}
