import 'package:flutter_test/flutter_test.dart';

import 'package:mental_health_helpline/services/external_links.dart';

void main() {
  group('smsUri', () {
    test('encodes spaces as %20, never as "+"', () {
      final Uri uri = smsUri(
        recipients: <String>['9876543210'],
        body: 'SOS: I need help right now. Please call me.',
      );

      expect(uri.scheme, 'sms');
      expect(uri.path, '9876543210');
      expect(uri.query, startsWith('body='));
      expect(uri.query, contains('%20'));
      expect(uri.query, isNot(contains('+')));
      expect(
        Uri.decodeComponent(uri.query.substring('body='.length)),
        'SOS: I need help right now. Please call me.',
      );
    });

    test('keeps a literal plus sign encoded as %2B', () {
      final Uri uri = smsUri(
        recipients: <String>['9876543210'],
        body: 'Call +91 98123 45678 now.',
      );

      expect(uri.query, contains('%2B'));
      expect(uri.query, isNot(contains('+')));
      expect(
        Uri.decodeComponent(uri.query.substring('body='.length)),
        'Call +91 98123 45678 now.',
      );
    });

    test('includes all recipients', () {
      final Uri uri = smsUri(
        recipients: <String>['9876543210', '+919812345678'],
        body: 'SOS',
      );

      expect(uri.path, '9876543210,+919812345678');
      expect(uri.query, 'body=SOS');
    });
  });

  group('whatsAppUri', () {
    test('adds +91 to 10-digit Indian numbers and strips + and spaces', () {
      const String body = 'SOS: I need help right now.';
      final Uri uri = whatsAppUri(phone: '98765 43210', body: body);

      expect(
        uri.toString(),
        'https://wa.me/919876543210?text=${Uri.encodeComponent(body)}',
      );
      expect(uri.host, 'wa.me');
      expect(uri.path, '/919876543210');
      expect(uri.query, startsWith('text='));
      expect(uri.query, isNot(contains('+')));
      expect(Uri.decodeComponent(uri.query.substring('text='.length)), body);
    });

    test('keeps the country code for numbers that already have one', () {
      final Uri uri = whatsAppUri(
        phone: '+91 98123 45678',
        body: 'SOS message',
      );

      expect(uri.path, '/919812345678');
      expect(uri.toString(), isNot(contains('+')));
      expect(uri.toString(), isNot(contains(' ')));
    });

    test('does not add +91 to other international numbers', () {
      final Uri uri = whatsAppUri(
        phone: '+44 7700 900123',
        body: 'SOS message',
      );

      expect(uri.path, '/447700900123');
    });
  });
}
