import '../entities/address.dart';
import '../entities/address_draft.dart';
import '../entities/place_address.dart';

/// The saved addresses of the signed in account, and the map behind them.
abstract interface class AddressesRepository {
  Future<List<Address>> list();

  Future<Address> create(AddressDraft draft);

  Future<Address> update(String id, AddressDraft draft);

  Future<void> delete(String id);

  Future<void> setDefault(String id);

  /// The street and city at a point, for the pin the shopper dropped.
  Future<PlaceAddress> locate({required double lat, required double lng});
}
