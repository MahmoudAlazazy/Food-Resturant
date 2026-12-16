/// One line of the cart.
class CartLine {
  const CartLine({
    required this.dishId,
    required this.name,
    required this.sizeLabel,
    required this.unitPriceDzd,
    required this.quantity,
  });

  final String dishId;
  final String name;
  final String sizeLabel;
  final int unitPriceDzd;
  final int quantity;

  int get totalDzd => unitPriceDzd * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
        dishId: dishId,
        name: name,
        sizeLabel: sizeLabel,
        unitPriceDzd: unitPriceDzd,
        quantity: quantity ?? this.quantity,
      );
}

/// Everything currently in the cart.
class CartState {
  const CartState({this.lines = const <CartLine>[]});

  final List<CartLine> lines;

  int get itemCount =>
      lines.fold(0, (int sum, CartLine line) => sum + line.quantity);

  int get totalDzd =>
      lines.fold(0, (int sum, CartLine line) => sum + line.totalDzd);
}
