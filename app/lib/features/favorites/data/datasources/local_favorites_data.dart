import '../../../../core/constants/app_assets.dart';
import '../../domain/entities/favorite_item.dart';

/// The five saved items the reference design shows. A restaurant carries its
/// place, a dish its price, so the second line always says what the item is.
///
/// They carry no rating: this list is a device-local seed, and a number copied
/// into it is a number the API never sent. A rating appears once the shopper
/// saves a dish from its own screen, where the API's numbers are read.
abstract final class LocalFavoritesData {
  static const List<FavoriteItem> items = <FavoriteItem>[
    FavoriteItem(
      id: 'pizza-31',
      title: 'Pizza 31',
      subtitle: 'Tahrir Square, Cairo',
      image: AppAssets.orderPizza,
      rating: 0,
      reviewCount: 0,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.restaurant,
    ),
    FavoriteItem(
      id: 'grilled-chicken',
      title: 'Grilled Chicken',
      subtitle: '1,350 EGP',
      image: AppAssets.orderChicken,
      rating: 0,
      reviewCount: 0,
      category: FavoriteCategory.grill,
      kind: FavoriteKind.dish,
      dishId: 'grilled-chicken',
    ),
    FavoriteItem(
      id: 'chicken-shawarma',
      title: 'Chicken Shawarma',
      subtitle: '820 EGP',
      image: AppAssets.orderShawarma,
      rating: 0,
      reviewCount: 0,
      category: FavoriteCategory.other,
      kind: FavoriteKind.dish,
      dishId: 'chicken-shawarma',
    ),
    FavoriteItem(
      id: 'margherita',
      title: 'Margherita',
      subtitle: 'From 640 EGP',
      image: AppAssets.dishMargherita,
      rating: 0,
      reviewCount: 0,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.dish,
      isFavorite: false,
      dishId: 'margherita',
    ),
    FavoriteItem(
      id: 'mushroom-pizza',
      title: 'Mushroom pizza',
      subtitle: '850 EGP',
      image: AppAssets.menuMushroomPizza,
      rating: 0,
      reviewCount: 0,
      category: FavoriteCategory.pizza,
      kind: FavoriteKind.dish,
      dishId: 'mushroom-pizza',
    ),
  ];
}
