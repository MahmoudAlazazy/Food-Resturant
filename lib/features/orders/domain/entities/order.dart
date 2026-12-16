/// One line of an order, enough to put the same dishes back in the cart.
class OrderItem {
  const OrderItem({
    required this.dishId,
    required this.name,
    required this.size,
    required this.variant,
    required this.quantity,
    required this.unitPriceEgp,
    this.originalUnitPriceEgp,
    this.discountPercent = 0,
  });

  final String dishId;
  final String name;
  final String size;
  final String variant;
  final int quantity;
  final int unitPriceEgp;
  final int? originalUnitPriceEgp;
  final int discountPercent;
}

/// One past or active order.
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.restaurantName,
    required this.image,
    required this.totalEgp,
    required this.isDelivered,
    this.items = const <OrderItem>[],
    this.placedAt,
    this.addressLabel = '',
    this.addressLine = '',
    this.addressCity = '',
    this.paymentLabel = '',
  });

  final String id;
  final String number;
  final String restaurantName;
  final String image;
  final int totalEgp;
  final bool isDelivered;
  final List<OrderItem> items;

  /// When the order was placed, as the API stored it.
  final DateTime? placedAt;

  final String addressLabel;
  final String addressLine;
  final String addressCity;
  final String paymentLabel;

  bool get canReorder => items.isNotEmpty;

  bool get hasAddress => addressLine.isNotEmpty;
}
