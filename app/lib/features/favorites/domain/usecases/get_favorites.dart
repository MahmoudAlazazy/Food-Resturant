import '../entities/favorite_item.dart';
import '../repositories/favorites_repository.dart';

/// Returns every saved item.
class GetFavorites {
  const GetFavorites(this._repository);

  final FavoritesRepository _repository;

  List<FavoriteItem> call() => _repository.items();
}
