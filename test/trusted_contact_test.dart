import 'package:flutter_test/flutter_test.dart';

import 'package:mental_health_helpline/models/trusted_contact.dart';

void main() {
  group('cleanPhoneNumber', () {
    test('removes spaces, dashes and brackets', () {
      expect(cleanPhoneNumber(' 98765 43210 '), '9876543210');
      expect(cleanPhoneNumber('+91 98765-43210'), '+919876543210');
      expect(cleanPhoneNumber('(080) 1234-5678'), '08012345678');
    });
  });

  group('validatePhoneNumber', () {
    test('accepts 10 to 15 digits with an optional leading +', () {
      expect(validatePhoneNumber('9876543210'), isNull);
      expect(validatePhoneNumber('+91 98765 43210'), isNull);
      expect(validatePhoneNumber('080 1234 5678'), isNull);
      expect(validatePhoneNumber('+123456789012345'), isNull);
    });

    test('rejects empty, too short and too long numbers', () {
      expect(validatePhoneNumber(''), isNotNull);
      expect(validatePhoneNumber('   '), isNotNull);
      expect(validatePhoneNumber('12345'), isNotNull);
      expect(validatePhoneNumber('123456789'), isNotNull); // 9 digits
      expect(validatePhoneNumber('1234567890123456'), isNotNull); // 16 digits
    });
  });

  group('validateContactName', () {
    test('accepts a normal name', () {
      expect(validateContactName('Amma'), isNull);
      expect(validateContactName('  Ravi Kumar '), isNull);
    });

    test('rejects empty and overly long names', () {
      expect(validateContactName(''), isNotNull);
      expect(validateContactName('   '), isNotNull);
      expect(validateContactName('a' * 41), isNotNull);
    });
  });

  test('TrustedContact survives a JSON round trip', () {
    const TrustedContact contact = TrustedContact(
      id: 'abc',
      name: 'Amma',
      phone: '+919876543210',
    );

    final TrustedContact copy = TrustedContact.fromJson(contact.toJson());

    expect(copy.id, 'abc');
    expect(copy.name, 'Amma');
    expect(copy.phone, '+919876543210');
  });
}
