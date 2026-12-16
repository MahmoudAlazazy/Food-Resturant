import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/profile/domain/phone_number.dart';

void main() {
  test('keeps a local mobile as the shopper types it', () {
    expect(PhoneNumber.normalize('01012345678'), '01012345678');
    expect(PhoneNumber.normalize('011 2345 6789'), '01123456789');
    expect(PhoneNumber.normalize('012-3456-7890'), '01234567890');
  });

  test('turns an international number into the local form', () {
    expect(PhoneNumber.normalize('+201012345678'), '01012345678');
    expect(PhoneNumber.normalize('00201012345678'), '01012345678');
    expect(PhoneNumber.normalize('201012345678'), '01012345678');
  });

  test('refuses numbers a mobile in Egypt cannot have', () {
    expect(PhoneNumber.normalize(''), isNull);
    expect(PhoneNumber.normalize('12345'), isNull);
    expect(PhoneNumber.normalize('01312345678'), isNull);
    expect(PhoneNumber.normalize('0101234567'), isNull);
    expect(PhoneNumber.normalize('010123456789'), isNull);
    expect(PhoneNumber.normalize('+213550123456'), isNull);
  });
}
