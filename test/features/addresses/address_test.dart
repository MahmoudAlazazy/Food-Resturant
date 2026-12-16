import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/addresses/domain/entities/address.dart';

void main() {
  test('an address keeps the map point, the details and the notes', () {
    final Address address = Address.fromJson(<String, dynamic>{
      'id': 'address-1',
      'label': 'Home',
      'line': '12 El Bahr Street',
      'city': 'Mansoura',
      'details': 'Building 4, 3rd floor, apt 7',
      'notes': 'Ring twice',
      'lat': 31.0409,
      'lng': 31.3785,
      'isDefault': true,
    });

    expect(address.title, 'Home · Mansoura');
    expect(address.kind, AddressLabel.home);
    expect(address.details, 'Building 4, 3rd floor, apt 7');
    expect(address.notes, 'Ring twice');
    expect(address.hasPoint, isTrue);
    expect(address.lat, 31.0409);
    expect(address.isDefault, isTrue);
  });

  test('an address saved without a map point is still a valid address', () {
    final Address address = Address.fromJson(<String, dynamic>{
      'id': 'home',
      'label': 'Home',
      'line': '12 Rue Didouche Mourad',
      'city': 'Algiers',
    });

    expect(address.hasPoint, isFalse);
    expect(address.details, '');
    expect(address.isDefault, isFalse);
  });

  test('a label the app does not know still gets an icon', () {
    const Address address = Address(
      id: 'a',
      label: 'Parents',
      line: '5 El Geish Street',
      city: 'Sohag',
    );

    expect(address.kind, AddressLabel.other);
    expect(address.title, 'Parents · Sohag');
  });
}
