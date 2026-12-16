import '../entities/favorite_item.dart';

/// Source of the saved restaurants, orders and dishes.
abstract interface class FavoritesRepository {
  List<FavoriteItem> items();
}
