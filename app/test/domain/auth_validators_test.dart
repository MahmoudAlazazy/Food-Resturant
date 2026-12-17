import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('name', () {
    test('refuses an empty or blank name', () {
      expect(AuthValidators.name(''), FieldError.required);
      expect(AuthValidators.name('   '), FieldError.required);
    });

    test('accepts a normal name', () {
      expect(AuthValidators.name('Amine'), isNull);
    });
  });

  group('email', () {
    test('refuses an empty address', () {
      expect(AuthValidators.email(''), FieldError.required);
    });

    test('refuses an address with no domain dot', () {
      expect(AuthValidators.email('amine@madar'), FieldError.invalidEmail);
      expect(AuthValidators.email('amine.madar.food'), FieldError.invalidEmail);
    });

    test('accepts a normal address and trims spaces', () {
      expect(AuthValidators.email(' amine@madar.food '), isNull);
    });
  });

  group('phone', () {
    test('refuses letters and short numbers', () {
      expect(AuthValidators.phone('+21355'), FieldError.invalidPhone);
      expect(AuthValidators.phone('call me'), FieldError.invalidPhone);
    });

    test('accepts a number with and without a plus', () {
      expect(AuthValidators.phone('+213550123456'), isNull);
      expect(AuthValidators.phone('01023117751'), isNull);
    });

    test('ignores spaces inside the number', () {
      expect(AuthValidators.phone('+213 550 123 456'), isNull);
    });
  });

  group('optionalPhone', () {
    test('lets the shopper sign up with no number', () {
      expect(AuthValidators.optionalPhone(''), isNull);
      expect(AuthValidators.optionalPhone('   '), isNull);
    });

    test('still refuses a number that is not one', () {
      expect(AuthValidators.optionalPhone('+21355'), FieldError.invalidPhone);
      expect(AuthValidators.optionalPhone('call me'), FieldError.invalidPhone);
      expect(AuthValidators.optionalPhone('+213550123456'), isNull);
    });
  });

  group('password', () {
    test('refuses empty, short, letter-only and digit-only values', () {
      expect(AuthValidators.password(''), FieldError.required);
      expect(AuthValidators.password('Ab1'), FieldError.weakPassword);
      expect(AuthValidators.password('abcdefgh'), FieldError.weakPassword);
      expect(AuthValidators.password('12345678'), FieldError.weakPassword);
    });

    test('accepts eight characters with a letter and a digit', () {
      expect(AuthValidators.password('Madar2026'), isNull);
    });
  });

  group('confirmPassword', () {
    test('refuses an empty or different value', () {
      expect(AuthValidators.confirmPassword('', 'Madar2026'), FieldError.required);
      expect(
        AuthValidators.confirmPassword('Madar2027', 'Madar2026'),
        FieldError.mismatch,
      );
    });

    test('accepts the same value', () {
      expect(AuthValidators.confirmPassword('Madar2026', 'Madar2026'), isNull);
    });
  });

  group('code', () {
    test('refuses anything that is not six digits', () {
      expect(AuthValidators.code('12345'), FieldError.invalidCode);
      expect(AuthValidators.code('12345a'), FieldError.invalidCode);
    });

    test('accepts six digits', () {
      expect(AuthValidators.code('123456'), isNull);
    });
  });
}
