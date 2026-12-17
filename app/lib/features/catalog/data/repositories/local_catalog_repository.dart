import '../../../../core/errors/app_failure.dart';
import '../../../search/domain/entities/search_results.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/cuisine_count.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/dishes_page.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';
import '../../domain/entities/restaurant_filter.dart';
import '../../domain/entities/restaurant_reviews.dart';
import '../../domain/entities/restaurants_page.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/local_catalog_data.dart';

/// Serves the bundled catalogue. Swapped for a remote implementation once the
/// API exists; the domain layer does not change.
class LocalCatalogRepository implements CatalogRepository {
  const LocalCatalogRepository();

  @override
  Future<HomeFeed> fetchHomeFeed({String? governorateId, String? unitId}) async => LocalCatalogData.homeFeed;

  @override
  Future<ExploreFeed> fetchExploreFeed({String? governorateId, String? unitId}) async => LocalCatalogData.exploreFeed;

  @override
  Future<ProductDetail> fetchProductDetail(String dishId) async {
    final ProductDetail? detail = LocalCatalogData.productDetails[dishId];
    if (detail != null) {
      return detail;
    }
    final Dish? dish = LocalCatalogData.dishById(dishId);
    if (dish == null) {
      throw DataFailure('No product found for dish $dishId');
    }
    return ProductDetail(
      dish: dish,
      heroImage: dish.image,
      gallery: <String>[dish.image],
      restaurantId: 'pizza-31',
      restaurantName: LocalCatalogData.pizza31Detail.restaurant.name,
      restaurantImage: LocalCatalogData.pizza31Detail.restaurant.image,
      address: LocalCatalogData.pizza31Detail.address,
      preparationMinutes: LocalCatalogData.pizza31Detail.restaurant.deliveryMin,
      cuisine: 'Italian',
      sizes: dish.sizes,
    );
  }

  @override
  Future<RestaurantsPage> fetchRestaurants(
    RestaurantFilter filter, {
    int page = 1,
    int pageSize = 20,
    String? cuisine,
  }) async {
    const List<Restaurant> all = LocalCatalogData.restaurants;
    final List<Restaurant> matching = switch (filter) {
      RestaurantFilter.all => all,
      RestaurantFilter.topRated =>
        all.where((Restaurant item) => item.isTopRated).toList(),
      RestaurantFilter.offers =>
        all.where((Restaurant item) => item.hasOffers).toList(),
    };
    return RestaurantsPage(items: matching, page: 1, hasMore: false);
  }

  @override
  Future<RestaurantDetail> fetchRestaurantDetail(String restaurantId) async {
    final RestaurantDetail? detail =
        LocalCatalogData.restaurantDetails[restaurantId];
    if (detail == null) {
      throw DataFailure('No restaurant found for id $restaurantId');
    }
    return detail;
  }

  @override
  Future<RestaurantReviews> fetchRestaurantReviews(String restaurantId) async {
    final RestaurantDetail? detail =
        LocalCatalogData.restaurantDetails[restaurantId];
    if (detail == null) {
      throw DataFailure('No restaurant found for id $restaurantId');
    }
    return RestaurantReviews(
      rating: detail.restaurant.rating,
      reviewCount: detail.restaurant.reviewCount,
      items: const <RestaurantReview>[],
    );
  }

  @override
  Future<SearchResults> search(String query) async {
    final String words = query.toLowerCase();
    final List<Dish> dishes = LocalCatalogData.dishes
        .where((Dish dish) => dish.name.toLowerCase().contains(words))
        .toList();
    final List<Restaurant> restaurants = LocalCatalogData.restaurants
        .where((Restaurant item) => item.name.toLowerCase().contains(words))
        .toList();
    return SearchResults(
      query: query,
      dishes: dishes,
      restaurants: restaurants,
    );
  }

  @override
  Future<DishesPage> fetchDishes({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  }) async {
    return const DishesPage(
      items: LocalCatalogData.dishes,
      page: 1,
      hasMore: false,
    );
  }

  @override
  Future<List<CuisineCount>> fetchCuisines() async {
    final Map<String, int> counts = <String, int>{};
    for (final Restaurant item in LocalCatalogData.restaurants) {
      counts[item.cuisine] = (counts[item.cuisine] ?? 0) + 1;
    }
    return <CuisineCount>[
      for (final MapEntry<String, int> entry in counts.entries)
        CuisineCount(cuisine: entry.key, count: entry.value),
    ];
  }

  @override
  Future<DishesPage> fetchPopularDishes({int page = 1, int pageSize = 20}) =>
      fetchDishes(page: page, pageSize: pageSize);

  @override
  Future<List<Category>> fetchCategories() async =>
      LocalCatalogData.categories;
}
