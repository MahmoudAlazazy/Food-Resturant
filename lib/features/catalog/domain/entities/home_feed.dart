import 'category.dart';
import 'dish.dart';
import 'offer.dart';

/// Everything the home screen renders.
class HomeFeed {
  const HomeFeed({
    required this.offers,
    required this.categories,
    required this.popularDishes,
  });

  final List<Offer> offers;
  final List<Category> categories;
  final List<Dish> popularDishes;
}
