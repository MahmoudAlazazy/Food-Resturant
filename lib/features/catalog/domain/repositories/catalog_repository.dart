import '../entities/explore_feed.dart';
import '../entities/home_feed.dart';
import '../entities/product_detail.dart';
import '../entities/restaurant.dart';
import '../entities/restaurant_detail.dart';
import '../entities/restaurant_filter.dart';

/// Read access to the food catalogue.
abstract interface class CatalogRepository {
  Future<HomeFeed> fetchHomeFeed({String? governorateId, String? unitId});

  Future<ExploreFeed> fetchExploreFeed({String? governorateId, String? unitId});

  Future<ProductDetail> fetchProductDetail(String dishId);

  Future<List<Restaurant>> fetchRestaurants(RestaurantFilter filter);

  Future<RestaurantDetail> fetchRestaurantDetail(String restaurantId);
}
