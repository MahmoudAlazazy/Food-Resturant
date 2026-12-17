import 'dish.dart';

/// One page of dishes, with what the next page needs.
class DishesPage {
  const DishesPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<Dish> items;
  final int page;
  final bool hasMore;
}
