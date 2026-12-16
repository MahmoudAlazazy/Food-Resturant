import '../entities/restaurant_detail.dart';
import '../repositories/catalog_repository.dart';

class GetRestaurantDetail {
  const GetRestaurantDetail(this._repository);

  final CatalogRepository _repository;

  Future<RestaurantDetail> call(String restaurantId) =>
      _repository.fetchRestaurantDetail(restaurantId);
}
