/// A restaurant listing: identity, cuisine, rating and delivery window.
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.deliveryMin,
    required this.deliveryMax,
    this.isTopRated = false,
    this.hasOffers = false,
  });

  final String id;
  final String name;
  final String cuisine;
  final String image;
  final double rating;
  final int reviewCount;
  final int deliveryMin;
  final int deliveryMax;
  final bool isTopRated;
  final bool hasOffers;
}
