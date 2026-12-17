import '../../../catalog/domain/entities/dish.dart';
import '../../../catalog/domain/entities/restaurant.dart';

/// What one search query found, split the way the screen shows it.
class SearchResults {
  const SearchResults({
    required this.query,
    required this.dishes,
    required this.restaurants,
  });

  static const SearchResults empty = SearchResults(
    query: '',
    dishes: <Dish>[],
    restaurants: <Restaurant>[],
  );

  final String query;
  final List<Dish> dishes;
  final List<Restaurant> restaurants;

  bool get isEmpty => dishes.isEmpty && restaurants.isEmpty;
}
