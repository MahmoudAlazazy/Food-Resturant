import '../../domain/entities/orders_feed.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/local_orders_data.dart';

class LocalOrdersRepository implements OrdersRepository {
  const LocalOrdersRepository();

  @override
  Future<OrdersFeed> fetchOrders() async => LocalOrdersData.orders;
}
