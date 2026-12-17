import 'favorite_item.dart';

/// Chip above the saved list.
enum FavoriteFilter { all, pizzas, grills, others }

extension FavoriteFilterX on FavoriteFilter {
  String get label => switch (this) {
        FavoriteFilter.all => 'All',
        FavoriteFilter.pizzas => 'Pizzas',
        FavoriteFilter.grills => 'Grills',
        FavoriteFilter.others => 'Others',
      };

  bool matches(FavoriteItem item) {
    if (!item.isFavorite) {
      return false;
    }
    return switch (this) {
      FavoriteFilter.all => true,
      FavoriteFilter.pizzas => item.category == FavoriteCategory.pizza,
      FavoriteFilter.grills => item.category == FavoriteCategory.grill,
      FavoriteFilter.others => item.category == FavoriteCategory.other,
    };
  }
}
