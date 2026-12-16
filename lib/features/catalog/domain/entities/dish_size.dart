/// One selectable portion of a dish, with its own price.
class DishSize {
  const DishSize({
    required this.label,
    required this.priceDzd,
  });

  final String label;
  final int priceDzd;
}
