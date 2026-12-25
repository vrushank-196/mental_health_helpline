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
}
