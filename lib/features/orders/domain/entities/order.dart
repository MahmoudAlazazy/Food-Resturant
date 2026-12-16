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
  });

  final String id;
  final String number;
  final String restaurantName;
  final String image;
  final int totalEgp;
  final bool isDelivered;
  final List<OrderItem> items;

  bool get canReorder => items.isNotEmpty;
}
