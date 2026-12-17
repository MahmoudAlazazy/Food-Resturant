/// One line of an order as the POS reads it from the API.
class OrderLine {
  const OrderLine({
    required this.name,
    required this.size,
    required this.quantity,
    required this.unitPriceEgp,
    required this.lineTotalEgp,
  });
  final String name, size;
  final int quantity, unitPriceEgp, lineTotalEgp;

  static OrderLine? fromJson(Object? value) {
    if (value is! Map) return null;
    final name = value['name'];
    final quantity = value['quantity'];
    final unit = value['unitPriceEgp'];
    if (name is! String || quantity is! num || unit is! num) return null;
    return OrderLine(
      name: name,
      size: value['size'] is String ? value['size'] as String : '',
      quantity: quantity.toInt(),
      unitPriceEgp: unit.toInt(),
      lineTotalEgp: value['lineTotalEgp'] is num
          ? (value['lineTotalEgp'] as num).toInt()
          : unit.toInt() * quantity.toInt(),
    );
  }
}

/// An order as the restaurant dashboard shows it.
class PosOrder {
  const PosOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.placedAt,
    required this.itemCount,
    required this.subtotalEgp,
    required this.deliveryFeeEgp,
    required this.totalEgp,
    this.customerName = '',
    this.customerPhone = '',
    this.deliveryAddress = '',
    this.paymentMethodLabel = '',
    this.lines = const [],
  });
  final String id, orderNumber, status;
  final DateTime? placedAt;
  final int itemCount, subtotalEgp, deliveryFeeEgp, totalEgp;
  final String customerName, customerPhone, deliveryAddress, paymentMethodLabel;
  final List<OrderLine> lines;

  static PosOrder? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final number = value['orderNumber'];
    if (id is! String || number == null) return null;
    final placed = value['placedAt'];
    return PosOrder(
      id: id,
      orderNumber: '$number',
      status: value['status'] is String ? value['status'] as String : '',
      placedAt: placed is String ? DateTime.tryParse(placed) : null,
      itemCount: value['itemCount'] is num ? (value['itemCount'] as num).toInt() : 0,
      subtotalEgp:
          value['subtotalEgp'] is num ? (value['subtotalEgp'] as num).toInt() : 0,
      deliveryFeeEgp: value['deliveryFeeEgp'] is num
          ? (value['deliveryFeeEgp'] as num).toInt()
          : 0,
      totalEgp: value['totalEgp'] is num ? (value['totalEgp'] as num).toInt() : 0,
      customerName:
          value['customerName'] is String ? value['customerName'] as String : '',
      customerPhone:
          value['customerPhone'] is String ? value['customerPhone'] as String : '',
      deliveryAddress: value['deliveryAddress'] is String
          ? value['deliveryAddress'] as String
          : '',
      paymentMethodLabel: value['paymentMethodLabel'] is String
          ? value['paymentMethodLabel'] as String
          : '',
      lines: value['items'] is List
          ? (value['items'] as List)
                .map(OrderLine.fromJson)
                .whereType<OrderLine>()
                .toList()
          : const [],
    );
  }
}

/// One page of orders plus the counts the filter tabs show.
class PosOrderPage {
  const PosOrderPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });
  final List<PosOrder> items;
  final int page, pageSize, total, totalPages;
  static const empty = PosOrderPage(
    items: [],
    page: 1,
    pageSize: 8,
    total: 0,
    totalPages: 1,
  );
}

/// What /restaurant/stats answers: how many orders sit in each status, what
/// they brought in, and which dishes sold most. All of it is all-time, which
/// is why the Reports page says so.
class PosOrderCounts {
  const PosOrderCounts({
    required this.all,
    required this.preparing,
    required this.onTheWay,
    required this.delivered,
    this.revenueEgp = 0,
    this.topDishes = const [],
  });
  final int all, preparing, onTheWay, delivered;
  final int revenueEgp;
  final List<TopDish> topDishes;
  static const empty = PosOrderCounts(
    all: 0,
    preparing: 0,
    onTheWay: 0,
    delivered: 0,
  );
}

class TopDish {
  const TopDish({
    required this.name,
    required this.quantity,
    required this.revenueEgp,
  });
  final String name;
  final int quantity, revenueEgp;
}

/// The statuses a restaurant can move an order through, in order.
const orderStatuses = ['preparing', 'on_the_way', 'delivered'];

String orderStatusLabel(String status) => switch (status) {
  'preparing' => 'Preparing',
  'on_the_way' => 'On the way',
  'delivered' => 'Delivered',
  _ => status,
};

String? nextOrderStatus(String status) {
  final index = orderStatuses.indexOf(status);
  if (index < 0 || index + 1 >= orderStatuses.length) return null;
  return orderStatuses[index + 1];
}
