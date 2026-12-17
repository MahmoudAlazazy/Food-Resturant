import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../locations/domain/entities/place.dart';
import '../../../locations/presentation/state/place_providers.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';
import '../../domain/entities/restaurant_filter.dart';
import '../../domain/entities/restaurant_reviews.dart';
import '../../domain/entities/restaurants_page.dart';
import '../../domain/usecases/get_explore_feed.dart';
import '../../domain/usecases/get_home_feed.dart';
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

final getRestaurantDetailUseCaseProvider = Provider<GetRestaurantDetail>(
  (ref) => GetRestaurantDetail(ref.watch(catalogRepositoryProvider)),
);

final getRestaurantReviewsUseCaseProvider = Provider<GetRestaurantReviews>(
  (ref) => GetRestaurantReviews(ref.watch(catalogRepositoryProvider)),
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
  bool _loading = false;

  @override
  Future<RestaurantsState> build() async {
    final RestaurantFilter filter = ref.watch(restaurantFilterProvider);
    final RestaurantsPage first =
        await ref.watch(getRestaurantsUseCaseProvider)(filter);
    _page = first.page;
    _filter = filter;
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
      final RestaurantsPage next =
          await ref.read(getRestaurantsUseCaseProvider)(_filter, page: _page + 1);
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
  String build() => 'burger';

  void select(String categoryId) => state = categoryId;
}
