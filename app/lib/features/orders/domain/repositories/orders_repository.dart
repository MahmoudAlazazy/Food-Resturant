import '../entities/order.dart';
import '../entities/orders_feed.dart';

abstract interface class OrdersRepository {
  Future<OrdersFeed> fetchOrders();

  /// Calls off an order the kitchen has not sent out yet, and answers with it
  /// in its new state.
  Future<Order> cancel(String id);
}
