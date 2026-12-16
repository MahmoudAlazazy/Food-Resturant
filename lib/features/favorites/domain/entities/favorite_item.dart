/// Group a saved item belongs to, used by the filter chips.
enum FavoriteCategory { pizza, grill, other }

/// What a saved item is, which decides where tapping it leads.
enum FavoriteKind { restaurant, order, dish }

/// One saved restaurant, order or dish.
class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.category,
    required this.kind,
    this.isFavorite = true,
    this.dishId,
  });

  final String id;
  final String title;
  final String subtitle;
  final String image;
  final double rating;
  final int reviewCount;
  final FavoriteCategory category;
  final FavoriteKind kind;
  final bool isFavorite;
  final String? dishId;

  FavoriteItem copyWith({bool? isFavorite}) => FavoriteItem(
        id: id,
        title: title,
        subtitle: subtitle,
        image: image,
        rating: rating,
        reviewCount: reviewCount,
        category: category,
        kind: kind,
        isFavorite: isFavorite ?? this.isFavorite,
        dishId: dishId,
      );
}
