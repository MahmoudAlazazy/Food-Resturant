import 'restaurant.dart';

/// One row of a restaurant menu.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.image,
    required this.priceDzd,
    this.priceStartsFrom = false,
  });

  final String id;
  final String name;
  final String image;
  final int priceDzd;
  final bool priceStartsFrom;
}

/// Restaurant header plus its menu.
class RestaurantDetail {
  const RestaurantDetail({
    required this.restaurant,
    required this.address,
    required this.menu,
  });

  final Restaurant restaurant;
  final String address;
  final List<MenuItem> menu;
}
