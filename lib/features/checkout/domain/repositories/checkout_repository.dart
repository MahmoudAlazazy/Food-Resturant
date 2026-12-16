import '../entities/checkout_options.dart';
import '../entities/place_order_line.dart';

/// Source of the checkout options and of the placed order.
abstract interface class CheckoutRepository {
  Future<CheckoutOptions> options();

  Future<String> placeOrder({required List<PlaceOrderLine> lines});

  /// Saves a payment method; cash on delivery carries no card digits.
  Future<void> addPaymentMethod({required String brand, String last4});
}
