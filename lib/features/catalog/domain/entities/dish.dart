import 'dish_size.dart';

/// A single dish shown on the home feed or on the product screen.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.image,
    required this.rating,
    required this.priceEgp,
    this.reviewCount,
    this.discountLabel,
    this.sizes = const <DishSize>[],
  });

  final String id;
  final String name;
  final String image;
  final double rating;
  final int priceEgp;
  final int? reviewCount;
  final String? discountLabel;
  final List<DishSize> sizes;
}
