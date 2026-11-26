import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/validators.dart';

void main() {
  group('Guest Name Validation', () {
    test('1. Empty name returns an error', () {
      expect(
        BookingValidators.validateGuestName(''),
        'Please enter your name',
      );
    });

    test('2. Null name returns an error', () {
      expect(
        BookingValidators.validateGuestName(null),
        'Please enter your name',
      );
    });

    test('3. Name with fewer than 3 characters returns an error', () {
      expect(
        BookingValidators.validateGuestName('Al'),
        'Name must have at least 3 characters',
      );
    });

    test('4. Valid name returns null', () {
      expect(BookingValidators.validateGuestName('Aisyah'), isNull);
    });
  });

  group('Phone Number Validation', () {
    test('5. Empty phone returns an error', () {
      expect(
        BookingValidators.validatePhone(''),
        'Please enter your phone number',
      );
    });

    test('6. Null phone returns an error', () {
      expect(
        BookingValidators.validatePhone(null),
        'Please enter your phone number',
      );
    });

    test('7. Nine digits returns an error', () {
      expect(
        BookingValidators.validatePhone('123456789'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('8. Twelve digits returns an error', () {
      expect(
        BookingValidators.validatePhone('012345678901'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('9. Phone containing letters returns an error', () {
      expect(
        BookingValidators.validatePhone('01234abcde'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('10. Valid 10-digit phone returns null', () {
      expect(BookingValidators.validatePhone('0123456789'), isNull);
    });

    test('11. Valid 11-digit phone returns null', () {
      expect(BookingValidators.validatePhone('01234567890'), isNull);
    });
  });

  group('Check-in Date Validation', () {
    test('12. Null date returns an error', () {
      expect(
        BookingValidators.validateCheckInDate(null),
        'Please select a check-in date',
      );
    });

    test('13. Valid date returns null', () {
      expect(
        BookingValidators.validateCheckInDate(DateTime(2026, 12, 1)),
        isNull,
      );
    });
  });

  group('Hotel Policy Validation', () {
    test('14. Unaccepted policy returns an error', () {
      expect(
        BookingValidators.validatePolicy(false),
        'Please accept the hotel policy',
      );
    });

    test('15. Accepted policy returns null', () {
      expect(BookingValidators.validatePolicy(true), isNull);
    });
  });
}
