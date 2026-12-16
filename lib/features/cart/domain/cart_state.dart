/// One line of the cart.
class CartLine {
  const CartLine({
    required this.dishId,
    required this.name,
    required this.image,
    required this.sizeLabel,
    required this.variantLabel,
    required this.unitPriceDzd,
    required this.quantity,
  });

  final String dishId;
  final String name;
  final String image;
  final String sizeLabel;
  final String variantLabel;
  final int unitPriceDzd;
  final int quantity;

  int get totalDzd => unitPriceDzd * quantity;

  String get subtitle => <String>[
        if (sizeLabel.isNotEmpty) sizeLabel,
        if (variantLabel.isNotEmpty) variantLabel,
      ].join(' \u2022 ');

  CartLine copyWith({int? quantity}) => CartLine(
        dishId: dishId,
        name: name,
        image: image,
        sizeLabel: sizeLabel,
        variantLabel: variantLabel,
        unitPriceDzd: unitPriceDzd,
        quantity: quantity ?? this.quantity,
      );
}

/// Everything currently in the cart.
class CartState {
  const CartState({
    this.lines = const <CartLine>[],
    this.deliveryFeeDzd = 0,
  });

  final List<CartLine> lines;
  final int deliveryFeeDzd;

  bool get isEmpty => lines.isEmpty;

  int get itemCount =>
      lines.fold(0, (int sum, CartLine line) => sum + line.quantity);

  int get subtotalDzd =>
      lines.fold(0, (int sum, CartLine line) => sum + line.totalDzd);

  int get totalDzd => isEmpty ? 0 : subtotalDzd + deliveryFeeDzd;
}
