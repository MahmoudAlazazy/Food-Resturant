/// One line of the cart.
class CartLine {
  const CartLine({
    required this.dishId,
    this.restaurantId = '',
    required this.name,
    required this.image,
    required this.sizeLabel,
    required this.variantLabel,
    required this.unitPriceEgp,
    required this.quantity,
    this.originalUnitPriceEgp,
    this.discountPercent = 0,
  });

  final String dishId;

  /// The kitchen this line comes from; a cart only ever holds one.
  final String restaurantId;
  final String name;
  final String image;
  final String sizeLabel;
  final String variantLabel;
  final int unitPriceEgp;

  /// The price before the dish discount, when the line has one.
  final int? originalUnitPriceEgp;

  /// The discount the line was priced with, 0 when it has none.
  final int discountPercent;

  final int quantity;

  int get totalEgp => unitPriceEgp * quantity;

  String get subtitle => <String>[
        if (sizeLabel.isNotEmpty) sizeLabel,
        if (variantLabel.isNotEmpty) variantLabel,
      ].join(' \u2022 ');

  CartLine copyWith({int? quantity}) => CartLine(
        dishId: dishId,
        restaurantId: restaurantId,
        name: name,
        image: image,
        sizeLabel: sizeLabel,
        variantLabel: variantLabel,
        unitPriceEgp: unitPriceEgp,
        originalUnitPriceEgp: originalUnitPriceEgp,
        discountPercent: discountPercent,
        quantity: quantity ?? this.quantity,
      );
}

/// Everything currently in the cart.
class CartState {
  const CartState({
    this.lines = const <CartLine>[],
    this.deliveryFeeEgp = 0,
    this.restaurantId = '',
    this.restaurantName = '',
  });

  final List<CartLine> lines;
  final int deliveryFeeEgp;

  /// The one restaurant this cart belongs to, empty when it is empty.
  final String restaurantId;
  final String restaurantName;

  bool get isEmpty => lines.isEmpty;

  int get itemCount =>
      lines.fold(0, (int sum, CartLine line) => sum + line.quantity);

  int get subtotalEgp =>
      lines.fold(0, (int sum, CartLine line) => sum + line.totalEgp);

  int get totalEgp => isEmpty ? 0 : subtotalEgp + deliveryFeeEgp;
}
