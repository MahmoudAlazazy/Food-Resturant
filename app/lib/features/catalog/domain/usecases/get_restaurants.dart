import '../entities/restaurant_filter.dart';
import '../entities/restaurants_page.dart';
import '../repositories/catalog_repository.dart';

class GetRestaurants {
  const GetRestaurants(this._repository);

  final CatalogRepository _repository;

  Future<RestaurantsPage> call(
    RestaurantFilter filter, {
    int page = 1,
    int pageSize = 20,
    String? cuisine,
  }) =>
      _repository.fetchRestaurants(
        filter,
        page: page,
        pageSize: pageSize,
        cuisine: cuisine,
      );
}
