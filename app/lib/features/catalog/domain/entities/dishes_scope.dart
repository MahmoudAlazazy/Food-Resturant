/// What a dish list is showing: the title he tapped, and the category it is
/// scoped to when it was opened from a category.
class DishesScope {
  const DishesScope({
    required this.title,
    this.categoryId,
    this.popular = false,
  });

  final String title;
  final String? categoryId;

  /// True for the ranked popular list, which the API orders by real orders.
  final bool popular;

  @override
  bool operator ==(Object other) =>
      other is DishesScope &&
      other.title == title &&
      other.categoryId == categoryId &&
      other.popular == popular;

  @override
  int get hashCode => Object.hash(title, categoryId, popular);
}
