import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/features/catalog/domain/entities/category.dart';
import 'package:madar_food/features/catalog/domain/entities/cuisine_count.dart';
import 'package:madar_food/features/catalog/domain/entities/dish.dart';
import 'package:madar_food/features/catalog/domain/entities/dishes_page.dart';
import 'package:madar_food/features/catalog/domain/entities/explore_feed.dart';
import 'package:madar_food/features/catalog/domain/entities/home_feed.dart';
import 'package:madar_food/features/catalog/domain/entities/product_detail.dart';
import 'package:madar_food/features/catalog/domain/entities/restaurant.dart';
import 'package:madar_food/features/catalog/domain/entities/restaurant_detail.dart';
import 'package:madar_food/features/catalog/domain/entities/restaurant_filter.dart';
import 'package:madar_food/features/catalog/domain/entities/restaurant_reviews.dart';
import 'package:madar_food/features/catalog/domain/entities/restaurants_page.dart';
import 'package:madar_food/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:madar_food/features/catalog/presentation/state/catalog_providers.dart';
import 'package:madar_food/features/search/domain/entities/search_results.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers the explore feed and can start failing on demand.
class FakeCatalogRepository implements CatalogRepository {
  int exploreCalls = 0;
  bool fail = false;

  @override
  Future<ExploreFeed> fetchExploreFeed({String? governorateId, String? unitId}) async {
    exploreCalls++;
    if (fail) {
      throw Exception('the server is down');
    }
    return ExploreFeed(
      combos: <ExploreItem>[
        ExploreDish(
          id: 'margherita',
          name: 'Margherita $exploreCalls',
          image: 'margherita',
          priceEgp: 640,
        ),
      ],
      specials: const <ExploreItem>[],
      nearbyRestaurants: const <ExploreItem>[],
      popularRestaurants: const <ExploreItem>[],
    );
  }

  @override
  Future<HomeFeed> fetchHomeFeed({String? governorateId, String? unitId}) => throw UnimplementedError();

  @override
  Future<ProductDetail> fetchProductDetail(String dishId) =>
      throw UnimplementedError();

  @override
  Future<RestaurantsPage> fetchRestaurants(
    RestaurantFilter filter, {
    int page = 1,
    int pageSize = 20,
    String? cuisine,
  }) =>
      Future<RestaurantsPage>.value(
        const RestaurantsPage(items: <Restaurant>[], page: 1, hasMore: false),
      );

  @override
  Future<RestaurantDetail> fetchRestaurantDetail(String restaurantId) =>
      throw UnimplementedError();

  @override
  Future<RestaurantReviews> fetchRestaurantReviews(String restaurantId) =>
      throw UnimplementedError();

  @override
  Future<DishesPage> fetchDishes({
    String? categoryId,
    int page = 1,
    int pageSize = 20,
  }) =>
      Future<DishesPage>.value(
        const DishesPage(items: <Dish>[], page: 1, hasMore: false),
      );

  @override
  Future<List<CuisineCount>> fetchCuisines() =>
      Future<List<CuisineCount>>.value(const <CuisineCount>[]);

  @override
  Future<DishesPage> fetchPopularDishes({int page = 1, int pageSize = 20}) =>
      Future<DishesPage>.value(
        const DishesPage(items: <Dish>[], page: 1, hasMore: false),
      );

  @override
  Future<List<Category>> fetchCategories() =>
      Future<List<Category>>.value(const <Category>[]);

  @override
  Future<SearchResults> search(String query) => Future<SearchResults>.value(
        const SearchResults(
          query: '',
          dishes: <Dish>[],
          restaurants: <Restaurant>[],
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));
  test('the feed is kept, so coming back to Explore needs no new request', () async {
    final FakeCatalogRepository repository = FakeCatalogRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(exploreFeedProvider.future);
    // Nothing is watching the provider any more: the tab was left behind.
    container.read(exploreFeedProvider.notifier);
    await pumpEventQueue();

    expect(repository.exploreCalls, 1);
    expect(container.read(exploreFeedProvider).value?.combos.length, 1);
  });

  test('a background refresh replaces the rows that are on screen', () async {
    final FakeCatalogRepository repository = FakeCatalogRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await container.read(exploreFeedProvider.future);

    await container.read(exploreFeedProvider.notifier).refresh();

    expect(repository.exploreCalls, 2);
    expect(container.read(exploreFeedProvider).value?.combos.single.name, 'Margherita 2');
  });

  test('a refresh that fails keeps the rows the shopper is looking at', () async {
    final FakeCatalogRepository repository = FakeCatalogRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await container.read(exploreFeedProvider.future);

    repository.fail = true;
    await container.read(exploreFeedProvider.notifier).refresh();

    final AsyncValue<ExploreFeed> value = container.read(exploreFeedProvider);
    expect(value.hasValue, isTrue);
    expect(value.value?.combos.single.name, 'Margherita 1');
  });
}
