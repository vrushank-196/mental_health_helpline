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
        contains(
          'https://www.google.com/maps/search/?api=1&query=12.971599,77.594566',
        ),
      );
    });

    test('formats negative coordinates correctly', () {
      final String message = buildSosMessage(
        latitude: -33.86882,
        longitude: -151.20929,
      );

      expect(message, contains('-33.868820'));
      expect(message, contains('-151.209290'));
      expect(message, contains('query=-33.868820,-151.209290'));
    });

    test('says the location could not be found when there is none', () {
      final String message = buildSosMessage();

      expect(message, contains('SOS'));
      expect(message, contains('I need help'));
      expect(message, contains('location could not be found'));
      expect(message, isNot(contains('google.com/maps')));
      expect(message, isNot(contains('My location:')));
    });

    test('treats a missing longitude the same as no location', () {
      final String message = buildSosMessage(latitude: 12.971599);

      expect(message, contains('location could not be found'));
      expect(message, isNot(contains('12.971599')));
    });
  });
}
