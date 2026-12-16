import '../entities/checkout_options.dart';

/// Source of the checkout options and of the placed order.
abstract interface class CheckoutRepository {
  CheckoutOptions options();

  Future<String> placeOrder({required int totalDzd, required int itemCount});
}
