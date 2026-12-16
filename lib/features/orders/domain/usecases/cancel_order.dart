import '../entities/order.dart';
import '../repositories/orders_repository.dart';

/// Calls off an order the kitchen has not started.
class CancelOrder {
  const CancelOrder(this._repository);

  final OrdersRepository _repository;

  Future<Order> call(String id) => _repository.cancel(id);
}
