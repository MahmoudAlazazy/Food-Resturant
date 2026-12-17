/// What a dish list is showing: the title he tapped, and the category it is
/// scoped to when it was opened from a category.
class DishesScope {
  const DishesScope({required this.title, this.categoryId});

  final String title;
  final String? categoryId;

  @override
  bool operator ==(Object other) =>
      other is DishesScope &&
      other.title == title &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(title, categoryId);
}
