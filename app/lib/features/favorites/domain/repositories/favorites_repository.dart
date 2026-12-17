import '../entities/favorite_item.dart';

/// Source of the saved restaurants, orders and dishes.
abstract interface class FavoritesRepository {
  /// The items the app ships with, shown until the saved list is read.
  List<FavoriteItem> items();

  /// The saved list from the last run, or null when nothing was saved yet.
  Future<List<FavoriteItem>?> load();

  /// Keeps the list so the next run starts with it.
  Future<void> save(List<FavoriteItem> items);
}
