import '../entities/place_order_line.dart';
import '../repositories/checkout_repository.dart';

/// Sends the order and returns its number.
class PlaceOrder {
  const PlaceOrder(this._repository);

  final CheckoutRepository _repository;

  Future<String> call({
    required List<PlaceOrderLine> lines,
    String restaurantId = '',
  }) => _repository.placeOrder(lines: lines, restaurantId: restaurantId);
}
