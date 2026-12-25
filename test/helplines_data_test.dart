import 'package:flutter_test/flutter_test.dart';

import 'package:mental_health_helpline/data/helplines.dart';

void main() {
  group('helpline data', () {
    test('contains only the phone numbers confirmed in the brief', () {
      final Set<String?> numbers = kHelplines
          .map((Helpline helpline) => helpline.number)
          .toSet();

      expect(numbers, <String?>{
        '14416',
        '1-800-891-4416',
        '112',
        null, // the placeholder has no number
      });
    });

    test('college counsellor is a clearly marked placeholder', () {
      final Helpline counsellor = kHelplines.singleWhere(
        (Helpline helpline) => helpline.id == 'college_counsellor',
      );

      expect(counsellor.isPlaceholder, isTrue);
      expect(counsellor.number, isNull);
      expect(counsellor.dialNumber, isNull);
      expect(counsellor.description.toLowerCase(), contains('placeholder'));
    });

    test('dialNumber gives digits only for the dialer', () {
      String? dialNumberOf(String shownNumber) => kHelplines
          .singleWhere((Helpline helpline) => helpline.number == shownNumber)
          .dialNumber;

      expect(dialNumberOf('14416'), '14416');
      expect(dialNumberOf('1-800-891-4416'), '18008914416');
      expect(dialNumberOf('112'), '112');
    });
  });
}
