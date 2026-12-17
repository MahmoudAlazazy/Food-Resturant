import '../entities/restaurant_reviews.dart';
import '../repositories/catalog_repository.dart';

class GetRestaurantReviews {
  const GetRestaurantReviews(this._repository);

  final CatalogRepository _repository;

  Future<RestaurantReviews> call(String restaurantId) =>
      _repository.fetchRestaurantReviews(restaurantId);
}
