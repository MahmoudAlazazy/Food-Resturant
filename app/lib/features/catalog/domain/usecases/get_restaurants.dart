import '../entities/restaurant.dart';
import '../entities/restaurant_filter.dart';
import '../repositories/catalog_repository.dart';

class GetRestaurants {
  const GetRestaurants(this._repository);

  final CatalogRepository _repository;

  Future<List<Restaurant>> call(RestaurantFilter filter) =>
      _repository.fetchRestaurants(filter);
}
