import '../../../../core/constants/app_assets.dart';
import '../../domain/entities/favorite_item.dart';

/// The five saved items the reference design shows. A restaurant carries its
/// place, a dish its price, so the second line always says what the item is.
abstract final class LocalFavoritesData {
  static const List<FavoriteItem> items = <FavoriteItem>[
    FavoriteItem(
      id: 'pizza-31',
      title: 'Pizza 31',
      subtitle: 'Place Audin, Algiers',
      image: AppAssets.orderPizza,
      rating: 4.8,
      reviewCount: 2300,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.restaurant,
    ),
    FavoriteItem(
      id: 'grilled-chicken',
      title: 'Grilled Chicken',
      subtitle: '1,350 DZD',
      image: AppAssets.orderChicken,
      rating: 4.7,
      reviewCount: 1600,
      category: FavoriteCategory.grill,
      kind: FavoriteKind.dish,
      dishId: 'grilled-chicken',
    ),
    FavoriteItem(
      id: 'chicken-shawarma',
      title: 'Chicken Shawarma',
      subtitle: '820 DZD',
      image: AppAssets.orderShawarma,
      rating: 4.8,
      reviewCount: 820,
      category: FavoriteCategory.other,
      kind: FavoriteKind.dish,
      dishId: 'chicken-shawarma',
    ),
    FavoriteItem(
      id: 'margherita',
      title: 'Margherita',
      subtitle: 'From 640 DZD',
      image: AppAssets.dishMargherita,
      rating: 4.7,
      reviewCount: 1200,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.dish,
      isFavorite: false,
      dishId: 'margherita',
    ),
    FavoriteItem(
      id: 'mushroom-pizza',
      title: 'Mushroom pizza',
      subtitle: '850 DZD',
      image: AppAssets.menuMushroomPizza,
      rating: 4.6,
      reviewCount: 640,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.dish,
      dishId: 'mushroom-pizza',
    ),
  ];
}
