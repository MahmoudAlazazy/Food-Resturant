import '../entities/orders_feed.dart';

abstract interface class OrdersRepository {
  Future<OrdersFeed> fetchOrders();
}
