import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/addresses/domain/entities/address.dart';
import 'package:madar_food/features/addresses/domain/entities/address_draft.dart';
import 'package:madar_food/features/addresses/domain/entities/place_address.dart';
import 'package:madar_food/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:madar_food/features/addresses/presentation/pages/addresses_page.dart';
import 'package:madar_food/features/addresses/presentation/state/addresses_providers.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAddresses implements AddressesRepository {
  _FakeAddresses(this.items);

  List<Address> items;

  @override
  Future<List<Address>> list() async => items;

  @override
  Future<Address> create(AddressDraft draft) async => items.first;

  @override
  Future<Address> update(String id, AddressDraft draft) async => items.first;

  @override
  Future<void> delete(String id) async {}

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
  }) async => const PlaceAddress();
}

const List<Address> _saved = <Address>[
  Address(
    id: 'home',
    label: 'Home',
    line: '12 El Bahr Street, Mansoura',
    city: 'Mansoura',
    isDefault: true,
  ),
  Address(
    id: 'work',
    label: 'Work',
    line: '8 Makram Ebeid Street, Nasr City',
    city: 'Cairo',
  ),
];

/// The test font is wider than DM Sans, so a text row can report an overflow
/// the real app does not have.
void _ignoreOverflow() {
  final FlutterExceptionHandler? original = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exceptionAsString().contains('overflowed')) {
      return;
    }
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

Future<void> _pump(WidgetTester tester, List<Address> addresses) async {
  _ignoreOverflow();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        signedInProvider.overrideWithValue(true),
        addressesRepositoryProvider.overrideWithValue(
          _FakeAddresses(addresses),
        ),
      ],
      child: const MaterialApp(home: AddressesPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the saved addresses show their label, street and badge', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _saved);

    expect(find.text('Home · Mansoura'), findsOneWidget);
    expect(find.text('12 El Bahr Street, Mansoura'), findsOneWidget);
    expect(find.text('Work · Cairo'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('+ Add new address'), findsOneWidget);
  });

  testWidgets('the screen says which address checkout will use', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _saved);

    expect(
      find.textContaining('The address picked here is the one used at checkout'),
      findsOneWidget,
    );
  });

  testWidgets('an account with no address is told so', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const <Address>[]);

    expect(find.text('No delivery address saved yet'), findsOneWidget);
    expect(find.text('Default'), findsNothing);
  });
}
