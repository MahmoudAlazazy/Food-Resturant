/// Icon of a food category. Kept free of Flutter types so the domain layer
/// does not depend on the framework.
enum CategoryIcon { burger, pizza, noodles, salad }

/// A food category chip on the home screen.
class Category {
  const Category({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final CategoryIcon icon;
}
