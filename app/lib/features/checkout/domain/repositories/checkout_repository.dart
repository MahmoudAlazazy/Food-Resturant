import '../entities/checkout_options.dart';
import '../entities/place_order_line.dart';

/// Source of the checkout options and of the placed order.
abstract interface class CheckoutRepository {
  Future<CheckoutOptions> options();

  Future<String> placeOrder({
    required List<PlaceOrderLine> lines,
    String restaurantId = '',
  });

  /// Saves a payment method; cash on delivery carries no card digits.
  Future<void> addPaymentMethod({required String brand, String last4});

  /// Renames a saved card.
  Future<void> renamePaymentMethod(String id, String brand);

  /// Makes a saved card the one checkout picks first.
  Future<void> setDefaultPaymentMethod(String id);

  /// Forgets a saved card.
  Future<void> deletePaymentMethod(String id);
}
