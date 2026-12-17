import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/local_favorites_repository.dart';
import '../../domain/entities/favorite_filter.dart';
import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/usecases/get_favorites.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => const LocalFavoritesRepository(),
);

final getFavoritesUseCaseProvider = Provider<GetFavorites>(
  (ref) => GetFavorites(ref.watch(favoritesRepositoryProvider)),
);

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<FavoriteItem>>(
  FavoritesNotifier.new,
);

final favoritesFilterProvider =
    NotifierProvider<FavoritesFilterNotifier, FavoriteFilter>(
  FavoritesFilterNotifier.new,
);

final favoriteCountsProvider = Provider<Map<FavoriteFilter, int>>(
  (ref) {
    final List<FavoriteItem> items = ref.watch(favoritesProvider);
    return <FavoriteFilter, int>{
      for (final FavoriteFilter filter in FavoriteFilter.values)
        filter: items.where(filter.matches).length,
    };
  },
);

final visibleFavoritesProvider = Provider<List<FavoriteItem>>(
  (ref) {
    final List<FavoriteItem> items = ref.watch(favoritesProvider);
    final FavoriteFilter filter = ref.watch(favoritesFilterProvider);
    return items.where(filter.matches).toList();
  },
);

final favoriteDishIdsProvider = Provider<Set<String>>(
  (ref) => ref
      .watch(favoritesProvider)
      .where((FavoriteItem item) => item.dishId != null && item.isFavorite)
      .map((FavoriteItem item) => item.dishId!)
      .toSet(),
);

class FavoritesNotifier extends Notifier<List<FavoriteItem>> {
  /// True once the shopper changed something, so a late read of the saved list
  /// cannot overwrite what they just did.
  bool _touched = false;

  @override
  List<FavoriteItem> build() {
    final FavoritesRepository repository = ref.watch(favoritesRepositoryProvider);
    final List<FavoriteItem> seed = ref.watch(getFavoritesUseCaseProvider)();
    Future<void>(() async {
      final List<FavoriteItem>? stored = await repository.load();
      if (!_touched && stored != null) {
        state = stored;
      }
    });
    return seed;
  }

  void _keep() {
    _touched = true;
    unawaited(ref.read(favoritesRepositoryProvider).save(state));
  }

  void toggle(String id) {
    state = <FavoriteItem>[
      for (final FavoriteItem item in state)
        if (item.id == id) item.copyWith(isFavorite: !item.isFavorite) else item,
    ];
    _keep();
  }

  void toggleDish({
    required String dishId,
    required String name,
    required String image,
    required double rating,
    required int reviewCount,
    required String priceLabel,
  }) {
    final int index = state.indexWhere(
      (FavoriteItem item) => item.dishId == dishId,
    );
    if (index == -1) {
      state = <FavoriteItem>[
        ...state,
        FavoriteItem(
          id: dishId,
          title: name,
          subtitle: priceLabel,
          image: image,
          rating: rating,
          reviewCount: reviewCount,
          category: FavoriteCategory.other,
          kind: FavoriteKind.dish,
          dishId: dishId,
        ),
      ];
      _keep();
      return;
    }
    toggle(state[index].id);
  }
}

class FavoritesFilterNotifier extends Notifier<FavoriteFilter> {
  @override
  FavoriteFilter build() => FavoriteFilter.all;

  void select(FavoriteFilter filter) => state = filter;
}
