/// One written review left on a restaurant.
class RestaurantReview {
  const RestaurantReview({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String userName;
  final int rating;
  final String comment;
  final DateTime? createdAt;
}

/// A restaurant's review summary plus the reviews themselves.
class RestaurantReviews {
  const RestaurantReviews({
    required this.rating,
    required this.reviewCount,
    required this.items,
  });

  final double rating;
  final int reviewCount;
  final List<RestaurantReview> items;
}
