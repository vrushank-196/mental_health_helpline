import 'package:flutter_test/flutter_test.dart';

import 'package:mental_health_helpline/services/sos_message.dart';

void main() {
  group('buildSosMessage', () {
    test('contains the coordinates and a Google Maps link', () {
      final String message = buildSosMessage(
        latitude: 12.971599,
        longitude: 77.594566,
      );

      expect(message, contains('SOS'));
      expect(message, contains('I need help'));
      expect(message, contains('12.971599'));
      expect(message, contains('77.594566'));
      expect(
        message,
        contains('https://maps.google.com/?q=12.971599,77.594566'),
      );
      expect(message, isNot(contains('Last known location')));
    });

    test('formats negative coordinates correctly', () {
      final String message = buildSosMessage(
        latitude: -33.86882,
        longitude: -151.20929,
      );

      expect(message, contains('-33.868820'));
      expect(message, contains('-151.209290'));
      expect(
        message,
        contains('https://maps.google.com/?q=-33.868820,-151.209290'),
      );
    });

    test('says the location could not be found when there is none', () {
      final String message = buildSosMessage();

      expect(message, contains('SOS'));
      expect(message, contains('I need help'));
      expect(message, contains('location could not be found'));
      expect(message, isNot(contains('maps.google.com')));
      expect(message, isNot(contains('My location:')));
    });

    test('treats a missing longitude the same as no location', () {
      final String message = buildSosMessage(latitude: 12.971599);

      expect(message, contains('location could not be found'));
      expect(message, isNot(contains('12.971599')));
    });

    test('includes the high-accuracy estimate for a fresh fix', () {
      final String message = buildSosMessage(
        latitude: 12.971599,
        longitude: 77.594566,
        accuracy: 14.6,
      );

      expect(message, contains('accurate to about 15 m'));
      expect(message, isNot(contains('Last known location')));
      expect(
        message,
        contains('https://maps.google.com/?q=12.971599,77.594566'),
      );
    });

    test('says a last known location is approximate and how old it is', () {
      final DateTime now = DateTime(2026, 12, 25, 12, 0);
      final String message = buildSosMessage(
        latitude: 12.971599,
        longitude: 77.594566,
        accuracy: 14.6,
        recordedAt: now.subtract(const Duration(minutes: 12)),
        now: now,
      );

      expect(message, contains('Last known location'));
      expect(message, contains('approximate'));
      expect(message, contains('about 12 minutes old'));
      expect(message, isNot(contains('accurate to about')));
      expect(message, contains('you may have moved since'));
      expect(message, contains('12.971599'));
      expect(message, contains('77.594566'));
      expect(
        message,
        contains('https://maps.google.com/?q=12.971599,77.594566'),
      );
    });

    test('describes older cached locations in hours or days', () {
      final DateTime now = DateTime(2026, 12, 25, 12, 0);

      expect(
        buildSosMessage(
          latitude: 12.97,
          longitude: 77.59,
          recordedAt: now.subtract(const Duration(hours: 3)),
          now: now,
        ),
        contains('about 3 hours old'),
      );
      expect(
        buildSosMessage(
          latitude: 12.97,
          longitude: 77.59,
          recordedAt: now.subtract(const Duration(days: 2)),
          now: now,
        ),
        contains('about 2 days old'),
      );
      expect(
        buildSosMessage(
          latitude: 12.97,
          longitude: 77.59,
          recordedAt: now.add(const Duration(seconds: 10)),
          now: now,
        ),
        contains('a few seconds old'),
      );
    });
  });
}
