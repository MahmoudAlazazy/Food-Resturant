import '../../../../core/network/api_client.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/address_draft.dart';
import '../../domain/entities/place_address.dart';
import '../../domain/repositories/addresses_repository.dart';
import '../datasources/nominatim_geocoding.dart';

/// Saved addresses from the API, places from OpenStreetMap.
class ApiAddressesRepository implements AddressesRepository {
  const ApiAddressesRepository(this._client, this._geocoding);

  final ApiClient _client;
  final NominatimGeocoding _geocoding;

  @override
  Future<List<Address>> list() async {
    final Map<String, dynamic> json = await _client.get('/user/addresses');
    final List<dynamic> items = json['items'] as List<dynamic>? ?? <dynamic>[];
    return items
        .whereType<Map<String, dynamic>>()
        .map(Address.fromJson)
        .toList();
  }

  @override
  Future<Address> create(AddressDraft draft) async {
    final Map<String, dynamic> json = await _client.post(
      '/user/addresses',
      draft.toJson(),
    );
    return Address.fromJson(json);
  }

  @override
  Future<Address> update(String id, AddressDraft draft) async {
    final Map<String, dynamic> json = await _client.patch(
      '/user/addresses/$id',
      draft.toJson(),
    );
    return Address.fromJson(json);
  }

  @override
  Future<void> delete(String id) async {
    await _client.delete('/user/addresses/$id');
  }

  @override
  Future<void> setDefault(String id) async {
    await _client.patch('/user/addresses/$id', <String, dynamic>{
      'isDefault': true,
    });
  }

  @override
  Future<PlaceAddress> locate({required double lat, required double lng}) {
    return _geocoding.reverse(lat: lat, lng: lng);
  }
}
