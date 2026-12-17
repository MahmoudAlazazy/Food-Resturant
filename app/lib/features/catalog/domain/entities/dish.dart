import 'dish_size.dart';

/// A single dish shown on the home feed or on the product screen.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.image,
    required this.rating,
    required this.priceEgp,
    this.restaurantRating = 0,
    this._finalPriceEgp,
    this.discountPercent = 0,
    this.reviewCount,
    this.discountLabel,
    this.sizes = const <DishSize>[],
  });

  final String id;
  final String name;
  final String image;
  final double rating;

  /// The rating of the restaurant that serves this dish. Nothing writes a
  /// per-dish rating yet, so this is what a card shows when the dish has none.
  final double restaurantRating;

  final int priceEgp;

  /// What the card shows: the dish's own rating, else the restaurant's, else
  /// nothing at all. A real 0 next to a photo reads as a bad dish.
  double get shownRating => rating > 0 ? rating : restaurantRating;

  final int? _finalPriceEgp;

  /// What the shopper pays after the dish's own discount.
  int get finalPriceEgp => _finalPriceEgp ?? priceEgp;

  /// 0 when the dish has no discount.
  final int discountPercent;

  final int? reviewCount;
  final String? discountLabel;
  final List<DishSize> sizes;
}
