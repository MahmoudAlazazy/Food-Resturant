import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/local_favorites_data.dart';

/// Serves the saved items from the bundled design data.
class LocalFavoritesRepository implements FavoritesRepository {
  const LocalFavoritesRepository();

  @override
  List<FavoriteItem> items() => LocalFavoritesData.items;
}
