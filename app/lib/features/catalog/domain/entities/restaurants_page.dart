import 'restaurant.dart';

/// One page of the restaurants list, as the API hands it out.
class RestaurantsPage {
  const RestaurantsPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<Restaurant> items;
  final int page;
  final bool hasMore;
}
