/// One selectable portion of a dish, with its own price.
class DishSize {
  const DishSize({
    required this.label,
    required this.priceEgp,
    this._finalPriceEgp,
  });

  final String label;
  final int priceEgp;

  final int? _finalPriceEgp;

  /// The price the shopper pays once the dish discount is applied.
  int get finalPriceEgp => _finalPriceEgp ?? priceEgp;
}
