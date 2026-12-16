import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/addresses/domain/entities/address.dart';
import 'package:madar_food/features/addresses/domain/entities/address_draft.dart';
import 'package:madar_food/features/addresses/domain/entities/place_address.dart';
import 'package:madar_food/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:madar_food/features/addresses/presentation/state/addresses_providers.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';

class _FakeAddresses implements AddressesRepository {
  _FakeAddresses(this.items);

  List<Address> items;

  @override
  Future<List<Address>> list() async => items;

  @override
  Future<Address> create(AddressDraft draft) async {
    final Address created = Address(
      id: 'address-${items.length + 1}',
      label: draft.label,
      line: draft.line,
      city: draft.city,
      details: draft.details,
      notes: draft.notes,
      lat: draft.lat,
      lng: draft.lng,
      isDefault: items.isEmpty,
    );
    items = <Address>[...items, created];
    return created;
  }

  @override
  Future<Address> update(String id, AddressDraft draft) async {
    items = items
        .map(
          (Address address) => address.id != id
              ? address
              : Address(
                  id: id,
                  label: draft.label,
                  line: draft.line,
                  city: draft.city,
                  details: draft.details,
                  notes: draft.notes,
                  lat: draft.lat,
                  lng: draft.lng,
                  isDefault: address.isDefault,
                ),
        )
        .toList();
    return items.firstWhere((Address address) => address.id == id);
  }

  @override
  Future<void> delete(String id) async {
    items = items.where((Address address) => address.id != id).toList();
  }

  @override
  Future<void> setDefault(String id) async {
    items = items
        .map((Address address) => address.copyWith(isDefault: address.id == id))
        .toList();
  }

  @override
  Future<PlaceAddress> locate({
    required double lat,
    required double lng,
  }) async => const PlaceAddress(street: '12 El Bahr Street', city: 'Mansoura');
}

const Address _home = Address(
  id: 'home',
  label: 'Home',
  line: '12 El Bahr Street',
  city: 'Mansoura',
  isDefault: true,
);

const Address _work = Address(
  id: 'work',
  label: 'Work',
  line: '8 Makram Ebeid Street',
  city: 'Cairo',
);

ProviderContainer _container(_FakeAddresses repository) {
  return ProviderContainer(
    overrides: [
      signedInProvider.overrideWithValue(true),
      addressesRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

void main() {
  test('the list opens on what the account saved', () async {
    final ProviderContainer container = _container(
      _FakeAddresses(<Address>[_home, _work]),
    );
    addTearDown(container.dispose);

    expect(await container.read(addressesProvider.future), <Address>[
      _home,
      _work,
    ]);
  });

  test('making an address the default clears the one before it', () async {
    final _FakeAddresses repository = _FakeAddresses(<Address>[_home, _work]);
    final ProviderContainer container = _container(repository);
    addTearDown(container.dispose);
    await container.read(addressesProvider.future);

    final bool done = await container
        .read(addressesProvider.notifier)
        .makeDefault('work');

    expect(done, isTrue);
    final List<Address> addresses = container.read(addressesProvider).value!;
    expect(addresses.where((Address a) => a.isDefault).length, 1);
    expect(addresses.firstWhere((Address a) => a.isDefault).id, 'work');
  });

  test('a saved address shows up in the list with its point', () async {
    final ProviderContainer container = _container(
      _FakeAddresses(<Address>[_home]),
    );
    addTearDown(container.dispose);
    await container.read(addressesProvider.future);

    final bool saved = await container
        .read(addressesProvider.notifier)
        .save(
          draft: const AddressDraft(
            label: 'Work',
            line: '8 Makram Ebeid Street',
            city: 'Cairo',
            lat: 30.0444,
            lng: 31.2357,
          ),
        );

    expect(saved, isTrue);
    final List<Address> addresses = container.read(addressesProvider).value!;
    expect(addresses.length, 2);
    expect(addresses.last.city, 'Cairo');
    expect(addresses.last.lat, 30.0444);
  });

  test('checkout uses the picked address, else the default', () {
    final List<Address> addresses = <Address>[_work, _home];

    expect(resolveAddressId(addresses, ''), 'home');
    expect(resolveAddressId(addresses, 'work'), 'work');
    expect(resolveAddressId(addresses, 'gone'), 'home');
    expect(resolveAddressId(const <Address>[], ''), '');
  });
}
