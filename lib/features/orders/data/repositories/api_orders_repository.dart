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
    final Map<String, dynamic> json = await _client.get('/me/orders');
    final List<dynamic> items = json['items'] as List<dynamic>? ?? <dynamic>[];
    final List<Order> orders = items
        .whereType<Map<String, dynamic>>()
        .map(_order)
        .toList();
    return OrdersFeed(
      active: orders
          .where((Order order) => !order.isDelivered)
          .toList(),
      past: orders.where((Order order) => order.isDelivered).toList(),
    );
  }

  Order _order(Map<String, dynamic> json) {
    final Map<String, dynamic>? restaurant =
        json['restaurant'] as Map<String, dynamic>?;
    final String restaurantId = json['restaurantId'] as String? ?? '';
    final String number = (json['id'] as String? ?? '').replaceFirst(
      'order-',
      '',
    );
    return Order(
      id: json['id'] as String? ?? '',
      number: number,
      restaurantName: restaurant?['name'] as String? ?? '',
      image: CatalogImageMap.restaurant(restaurantId),
      totalEgp: (json['totalEgp'] as num?)?.toInt() ?? 0,
      isDelivered: json['status'] == 'delivered',
      items: _items(json['items']),
    );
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
