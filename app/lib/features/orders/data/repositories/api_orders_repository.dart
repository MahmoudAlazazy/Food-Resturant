import '../../../../core/network/api_client.dart';
import '../../../catalog/data/datasources/catalog_image_map.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/orders_feed.dart';
import '../../domain/repositories/orders_repository.dart';

/// Reads the order history from the API and splits it into the two tabs.
class ApiOrdersRepository implements OrdersRepository {
  const ApiOrdersRepository(this._client);

  final ApiClient _client;

  @override
  Future<OrdersFeed> fetchOrders() async {
    final Map<String, dynamic> json = await _client.get('/user/orders');
    final List<dynamic> items = json['items'] as List<dynamic>? ?? <dynamic>[];
    final List<Order> orders = items
        .whereType<Map<String, dynamic>>()
        .map(_order)
        .toList();
    return OrdersFeed(
      active: orders.where((Order order) => order.isActive).toList(),
      past: orders.where((Order order) => !order.isActive).toList(),
    );
  }

  @override
  Future<Order> cancel(String id) async {
    final Map<String, dynamic> json = await _client.post(
      '/user/orders/$id/cancel',
      const <String, dynamic>{},
    );
    return _order(json);
  }

  Order _order(Map<String, dynamic> json) {
    final Map<String, dynamic>? restaurant =
        json['restaurant'] as Map<String, dynamic>?;
    final String restaurantId = json['restaurantId'] as String? ?? '';
    final Map<String, dynamic>? address =
        json['address'] as Map<String, dynamic>?;
    final String number = (json['id'] as String? ?? '').replaceFirst(
      'order-',
      '',
    );
    return Order(
      id: json['id'] as String? ?? '',
      number: number,
      restaurantName: restaurant?['name'] as String? ?? '',
      image: (restaurant?['image'] as String? ?? '').trim().isEmpty
          ? CatalogImageMap.restaurant(restaurantId)
          : (restaurant!['image'] as String).trim(),
      totalEgp: (json['totalEgp'] as num?)?.toInt() ?? 0,
      subtotalEgp: (json['subtotalEgp'] as num?)?.toInt() ?? 0,
      deliveryFeeEgp: (json['deliveryFeeEgp'] as num?)?.toInt() ?? 0,
      restaurantId: json['restaurantId'] as String? ?? '',
      status: OrderStatus.fromApi(json['status']),
      items: _items(json['items']),
      placedAt: DateTime.tryParse(json['placedAt'] as String? ?? ''),
      addressLabel: address?['label'] as String? ?? '',
      addressLine: address?['line'] as String? ?? '',
      addressCity: address?['city'] as String? ?? '',
      paymentLabel: _paymentLabel(json['paymentMethod']),
    );
  }

  /// "Visa **** 4242", or just the brand for cash on delivery.
  String _paymentLabel(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      return '';
    }
    final String brand = raw['brand'] as String? ?? '';
    final String last4 = raw['last4'] as String? ?? '';
    return last4.isEmpty ? brand : '$brand \u2022\u2022\u2022\u2022 $last4';
  }

  List<OrderItem> _items(Object? raw) {
    if (raw is! List) {
      return const <OrderItem>[];
    }
    return raw
        .whereType<Map<String, dynamic>>()
        .map(
          (Map<String, dynamic> item) => OrderItem(
            dishId: item['dishId'] as String? ?? '',
            name: item['name'] as String? ?? '',
            size: item['size'] as String? ?? '',
            variant: item['variant'] as String? ?? '',
            quantity: (item['quantity'] as num?)?.toInt() ?? 1,
            unitPriceEgp: (item['unitPriceEgp'] as num?)?.toInt() ?? 0,
            originalUnitPriceEgp:
                (item['originalUnitPriceEgp'] as num?)?.toInt(),
            discountPercent: (item['discountPercent'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((OrderItem item) => item.dishId.isNotEmpty)
        .toList();
  }
}
