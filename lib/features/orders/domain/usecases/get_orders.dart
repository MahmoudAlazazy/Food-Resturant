import '../entities/orders_feed.dart';
import '../repositories/orders_repository.dart';

class GetOrders {
  const GetOrders(this._repository);

  final OrdersRepository _repository;

  Future<OrdersFeed> call() => _repository.fetchOrders();
}
