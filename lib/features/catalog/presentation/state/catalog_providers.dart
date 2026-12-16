import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../domain/entities/explore_feed.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/product_detail.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/restaurant_detail.dart';
import '../../domain/entities/restaurant_filter.dart';
import '../../domain/usecases/get_explore_feed.dart';
import '../../domain/usecases/get_home_feed.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../../domain/usecases/get_restaurant_detail.dart';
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

final homeFeedProvider = FutureProvider<HomeFeed>(
  (ref) => ref.watch(getHomeFeedUseCaseProvider)(),
);

final exploreFeedProvider = AsyncNotifierProvider<ExploreFeedNotifier, ExploreFeed>(
  ExploreFeedNotifier.new,
);

final productDetailProvider = FutureProvider.family<ProductDetail, String>(
  (ref, String dishId) => ref.watch(getProductDetailUseCaseProvider)(dishId),
);

final restaurantsProvider = FutureProvider<List<Restaurant>>(
  (ref) => ref.watch(getRestaurantsUseCaseProvider)(
        ref.watch(restaurantFilterProvider),
      ),
);

final restaurantDetailProvider = FutureProvider.family<RestaurantDetail, String>(
  (ref, String restaurantId) =>
      ref.watch(getRestaurantDetailUseCaseProvider)(restaurantId),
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
    return ref.watch(getExploreFeedUseCaseProvider)();
  }

  /// Re-reads the feed without hiding what is already on screen. A failed
  /// refresh keeps the feed the shopper is looking at.
  Future<void> refresh() async {
    if (state.isLoading) {
      return;
    }
    final AsyncValue<ExploreFeed> next = await AsyncValue.guard<ExploreFeed>(
      () => ref.read(getExploreFeedUseCaseProvider)(),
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
