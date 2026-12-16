import '../entities/place.dart';

/// The governorates and units the shopper can pick from.
abstract interface class LocationsRepository {
  Future<List<Governorate>> tree();
}
