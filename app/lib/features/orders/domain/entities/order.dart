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

/// Where an order is in the kitchen, as the API reports it.
enum OrderStatus {
  preparing('preparing'),
  onTheWay('on_the_way'),
  delivered('delivered'),
  cancelled('cancelled');

  const OrderStatus(this.api);

  final String api;

  static OrderStatus fromApi(Object? raw) {
    return OrderStatus.values.firstWhere(
      (OrderStatus status) => status.api == raw,
      orElse: () => OrderStatus.preparing,
    );
  }
}

/// One past or active order.
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.restaurantName,
    required this.image,
    required this.totalEgp,
    this.subtotalEgp = 0,
    this.deliveryFeeEgp = 0,
    this.restaurantId = '',
    this.status = OrderStatus.preparing,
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

  /// What the dishes cost before the delivery fee, as the API reports it.
  final int subtotalEgp;

  /// The delivery fee the order carried, as the API reports it.
  final int deliveryFeeEgp;

  /// The kitchen the order came from.
  final String restaurantId;
  final OrderStatus status;
  final List<OrderItem> items;

  /// When the order was placed, as the API stored it.
  final DateTime? placedAt;

  final String addressLabel;
  final String addressLine;
  final String addressCity;
  final String paymentLabel;

  bool get isDelivered => status == OrderStatus.delivered;

  /// Still on its way: the only orders the Active tab lists.
  bool get isActive =>
      status == OrderStatus.preparing || status == OrderStatus.onTheWay;

  /// The shopper can call it off only until the kitchen sends it out.
  bool get canCancel => status == OrderStatus.preparing;

  bool get canReorder => items.isNotEmpty;

  bool get hasAddress => addressLine.isNotEmpty;
}
