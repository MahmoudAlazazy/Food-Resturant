/// An entry of an explore row: either a dish with a price or a restaurant
/// with a delivery window.
sealed class ExploreItem {
  const ExploreItem({
    required this.id,
    required this.name,
    required this.image,
  });

  final String id;
  final String name;
  final String image;
}

final class ExploreDish extends ExploreItem {
  const ExploreDish({
    required super.id,
    required super.name,
    required super.image,
    required this.priceDzd,
  });

  final int priceDzd;
}

final class ExploreRestaurant extends ExploreItem {
  const ExploreRestaurant({
    required super.id,
    required super.name,
    required super.image,
    required this.deliveryMin,
    required this.deliveryMax,
  });

  final int deliveryMin;
  final int deliveryMax;
}

/// The four rows of the explore screen.
class ExploreFeed {
  const ExploreFeed({
    required this.combos,
    required this.specials,
    required this.nearbyRestaurants,
    required this.popularRestaurants,
  });

  final List<ExploreItem> combos;
  final List<ExploreItem> specials;
  final List<ExploreItem> nearbyRestaurants;
  final List<ExploreItem> popularRestaurants;
}
