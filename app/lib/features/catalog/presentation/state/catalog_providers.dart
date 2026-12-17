import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../locations/domain/entities/place.dart';
import '../../../locations/presentation/state/place_providers.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/cuisine_count.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/dishes_page.dart';
import '../../domain/entities/dishes_scope.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';
import '../../domain/entities/restaurant_filter.dart';
import '../../domain/entities/restaurant_reviews.dart';
import '../../domain/entities/restaurants_page.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_cuisines.dart';
import '../../domain/usecases/get_dishes.dart';
import '../../domain/usecases/get_explore_feed.dart';
import '../../domain/usecases/get_home_feed.dart';
import '../../domain/usecases/get_popular_dishes.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../../domain/usecases/get_restaurant_detail.dart';
import '../../domain/usecases/get_restaurant_reviews.dart';
import '../../domain/usecases/get_restaurants.dart';

final getHomeFeedUseCaseProvider = Provider<GetHomeFeed>(
  (ref) => GetHomeFeed(ref.watch(catalogRepositoryProvider)),
);

final getExploreFeedUseCaseProvider = Provider<GetExploreFeed>(
  (ref) => GetExploreFeed(ref.watch(catalogRepositoryProvider)),
);

final getProductDetailUseCaseProvider = Provider<GetProductDetail>(
  (ref) => GetProductDetail(ref.watch(catalogRepositoryProvider)),
);

final getRestaurantsUseCaseProvider = Provider<GetRestaurants>(
  (ref) => GetRestaurants(ref.watch(catalogRepositoryProvider)),
);

final getCuisinesUseCaseProvider = Provider<GetCuisines>(
  (ref) => GetCuisines(ref.watch(catalogRepositoryProvider)),
);

/// The merchant cuisines shown on the Categories screen.
final cuisinesProvider = FutureProvider<List<CuisineCount>>(
  (ref) => ref.watch(getCuisinesUseCaseProvider)(),
);

/// The cuisine the merchants list is filtered to, empty for all of them.
final restaurantsCuisineProvider =
    NotifierProvider<RestaurantsCuisineNotifier, String>(
  RestaurantsCuisineNotifier.new,
);

class RestaurantsCuisineNotifier extends Notifier<String> {
  @override
  String build() => '';

  void select(String cuisine) => state = cuisine;
}

final getRestaurantDetailUseCaseProvider = Provider<GetRestaurantDetail>(
  (ref) => GetRestaurantDetail(ref.watch(catalogRepositoryProvider)),
);

final getRestaurantReviewsUseCaseProvider = Provider<GetRestaurantReviews>(
  (ref) => GetRestaurantReviews(ref.watch(catalogRepositoryProvider)),
);

final getDishesUseCaseProvider = Provider<GetDishes>(
  (ref) => GetDishes(ref.watch(catalogRepositoryProvider)),
);

final getCategoriesUseCaseProvider = Provider<GetCategories>(
  (ref) => GetCategories(ref.watch(catalogRepositoryProvider)),
);

final getPopularDishesUseCaseProvider = Provider<GetPopularDishes>(
  (ref) => GetPopularDishes(ref.watch(catalogRepositoryProvider)),
);

final homeFeedProvider = FutureProvider<HomeFeed>((ref) {
  final PlaceSelection place = ref.watch(selectedPlaceProvider);
  return ref.watch(getHomeFeedUseCaseProvider)(
    governorateId: place.governorateId,
    unitId: place.unitId,
  );
});

final exploreFeedProvider = AsyncNotifierProvider<ExploreFeedNotifier, ExploreFeed>(
  ExploreFeedNotifier.new,
);

final productDetailProvider = FutureProvider.family<ProductDetail, String>(
  (ref, String dishId) => ref.watch(getProductDetailUseCaseProvider)(dishId),
);

/// The restaurants list, one page at a time: the first page on open, the next
/// page when the list reaches its end.
final restaurantsProvider =
    AsyncNotifierProvider<RestaurantsNotifier, RestaurantsState>(
  RestaurantsNotifier.new,
);

class RestaurantsState {
  const RestaurantsState({
    required this.items,
    required this.hasMore,
    this.loadingMore = false,
  });

  final List<Restaurant> items;
  final bool hasMore;
  final bool loadingMore;

  RestaurantsState copyWith({bool? loadingMore}) => RestaurantsState(
        items: items,
        hasMore: hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

class RestaurantsNotifier extends AsyncNotifier<RestaurantsState> {
  int _page = 1;
  RestaurantFilter _filter = RestaurantFilter.all;
  String _cuisine = '';
  bool _loading = false;

  @override
  Future<RestaurantsState> build() async {
    final RestaurantFilter filter = ref.watch(restaurantFilterProvider);
    final String cuisine = ref.watch(restaurantsCuisineProvider);
    final RestaurantsPage first = await ref.watch(getRestaurantsUseCaseProvider)(
      filter,
      cuisine: cuisine.isEmpty ? null : cuisine,
    );
    _page = first.page;
    _filter = filter;
    _cuisine = cuisine;
    return RestaurantsState(items: first.items, hasMore: first.hasMore);
  }

  /// Loads the next page. Safe to call while a page is already on its way.
  Future<void> loadMore() async {
    final RestaurantsState? current = state.value;
    if (current == null || !current.hasMore || _loading) {
      return;
    }
    _loading = true;
    state = AsyncData<RestaurantsState>(current.copyWith(loadingMore: true));
    try {
      final RestaurantsPage next = await ref.read(getRestaurantsUseCaseProvider)(
        _filter,
        page: _page + 1,
        cuisine: _cuisine.isEmpty ? null : _cuisine,
      );
      _page = next.page;
      state = AsyncData<RestaurantsState>(
        RestaurantsState(
          items: <Restaurant>[...current.items, ...next.items],
          hasMore: next.hasMore,
        ),
      );
    } catch (_) {
      state = AsyncData<RestaurantsState>(current.copyWith(loadingMore: false));
    } finally {
      _loading = false;
    }
  }
}

final restaurantDetailProvider = FutureProvider.family<RestaurantDetail, String>(
  (ref, String restaurantId) =>
      ref.watch(getRestaurantDetailUseCaseProvider)(restaurantId),
);

final restaurantReviewsProvider =
    FutureProvider.family<RestaurantReviews, String>(
  (ref, String restaurantId) =>
      ref.watch(getRestaurantReviewsUseCaseProvider)(restaurantId),
);

final restaurantFilterProvider =
    NotifierProvider<RestaurantFilterNotifier, RestaurantFilter>(
  RestaurantFilterNotifier.new,
);

/// Holds the Explore feed for the whole session, so coming back to the tab
/// shows the dishes already loaded instead of a spinner.
class ExploreFeedNotifier extends AsyncNotifier<ExploreFeed> {
  @override
  Future<ExploreFeed> build() {
    ref.keepAlive();
    final PlaceSelection place = ref.watch(selectedPlaceProvider);
    return ref.watch(getExploreFeedUseCaseProvider)(
      governorateId: place.governorateId,
      unitId: place.unitId,
    );
  }

  /// Re-reads the feed without hiding what is already on screen. A failed
  /// refresh keeps the feed the shopper is looking at.
  Future<void> refresh() async {
    if (state.isLoading) {
      return;
    }
    final PlaceSelection place = ref.read(selectedPlaceProvider);
    final AsyncValue<ExploreFeed> next = await AsyncValue.guard<ExploreFeed>(
      () => ref.read(getExploreFeedUseCaseProvider)(
        governorateId: place.governorateId,
        unitId: place.unitId,
      ),
    );
    if (next.hasValue) {
      state = next;
    }
  }
}

class RestaurantFilterNotifier extends Notifier<RestaurantFilter> {
  @override
  RestaurantFilter build() => RestaurantFilter.all;

  void select(RestaurantFilter filter) => state = filter;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
  SelectedCategoryNotifier.new,
);

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void select(String categoryId) => state = categoryId;
}

/// The categories shown as chips on Home.
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(getCategoriesUseCaseProvider)(),
);

/// The dishes of one category, used by the chips on Home.
final categoryDishesProvider =
    FutureProvider.family<List<Dish>, String>((ref, String categoryId) async {
  final DishesPage page =
      await ref.watch(getDishesUseCaseProvider)(categoryId: categoryId);
  return page.items;
});

/// The dish list screen: the scope it was opened with and the pages loaded so
/// far. One screen is open at a time, so it is a single controller.
final dishesListProvider =
    NotifierProvider<DishesListNotifier, DishesListState>(
  DishesListNotifier.new,
);

class DishesListState {
  const DishesListState({
    this.scope,
    this.items = const <Dish>[],
    this.hasMore = false,
    this.loading = false,
    this.failed = false,
  });

  final DishesScope? scope;
  final List<Dish> items;
  final bool hasMore;
  final bool loading;
  final bool failed;

  DishesListState copyWith({
    DishesScope? scope,
    List<Dish>? items,
    bool? hasMore,
    bool? loading,
    bool? failed,
  }) =>
      DishesListState(
        scope: scope ?? this.scope,
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
      );
}

class DishesListNotifier extends Notifier<DishesListState> {
  int _page = 1;

  @override
  DishesListState build() => const DishesListState();

  /// Opens the list for a scope, loading its first page.
  Future<void> open(DishesScope scope) async {
    if (state.scope == scope && state.items.isNotEmpty) {
      return;
    }
    state = DishesListState(scope: scope, loading: true);
    try {
      final DishesPage first = scope.popular
          ? await ref.read(getPopularDishesUseCaseProvider)()
          : await ref.read(getDishesUseCaseProvider)(
              categoryId: scope.categoryId,
            );
      _page = first.page;
      state = DishesListState(
        scope: scope,
        items: first.items,
        hasMore: first.hasMore,
      );
    } catch (_) {
      state = DishesListState(scope: scope, failed: true);
    }
  }

  /// Loads the next page. Safe to call while a page is already on its way.
  Future<void> loadMore() async {
    final DishesListState current = state;
    final DishesScope? scope = current.scope;
    if (scope == null || !current.hasMore || current.loading) {
      return;
    }
    state = current.copyWith(loading: true);
    try {
      final DishesPage next = scope.popular
          ? await ref.read(getPopularDishesUseCaseProvider)(page: _page + 1)
          : await ref.read(getDishesUseCaseProvider)(
              categoryId: scope.categoryId,
              page: _page + 1,
            );
      _page = next.page;
      state = DishesListState(
        scope: scope,
        items: <Dish>[...current.items, ...next.items],
        hasMore: next.hasMore,
      );
    } catch (_) {
      state = current.copyWith(loading: false);
    }
  }
}
