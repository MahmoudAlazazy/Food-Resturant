/// One selectable portion of a dish, with its own price.
class DishSize {
  const DishSize({
    required this.label,
    required this.priceEgp,
  });

  final String label;
  final int priceEgp;
}
