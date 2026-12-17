import '../../../search/domain/entities/search_results.dart';
import '../entities/category.dart';
import '../entities/cuisine_count.dart';
import '../entities/dishes_page.dart';
import '../entities/explore_feed.dart';
import '../entities/home_feed.dart';
import '../entities/product_detail.dart';
import '../entities/restaurant_detail.dart';
import '../entities/restaurant_filter.dart';
import '../entities/restaurant_reviews.dart';
import '../entities/restaurants_page.dart';

/// Read access to the food catalogue.
abstract interface class CatalogRepository {
  Future<HomeFeed> fetchHomeFeed({String? governorateId, String? unitId});

  Future<ExploreFeed> fetchExploreFeed({String? governorateId, String? unitId});

  Future<ProductDetail> fetchProductDetail(String dishId);

  Future<RestaurantsPage> fetchRestaurants(
    RestaurantFilter filter, {
    int page = 1,
    int pageSize = 20,
    String? cuisine,
  });

  Future<RestaurantDetail> fetchRestaurantDetail(String restaurantId);

  Future<RestaurantReviews> fetchRestaurantReviews(String restaurantId);

  /// Dishes and restaurants matching the words the shopper typed.
  Future<SearchResults> search(String query);

  /// One page of dishes, optionally only a category's dishes.
  Future<DishesPage> fetchDishes({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  });

  /// The merchant cuisines and how many restaurants each holds.
  Future<List<CuisineCount>> fetchCuisines();

  /// One page of the dishes ranked by real orders.
  Future<DishesPage> fetchPopularDishes({int page = 1, int pageSize = 20});

  /// The food categories shown as chips on Home.
  Future<List<Category>> fetchCategories();
}
