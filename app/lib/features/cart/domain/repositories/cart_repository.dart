import '../cart_state.dart';

/// Reads and writes the shopper's cart.
abstract interface class CartRepository {
  /// The cart the server holds, so a reload brings the same lines back.
  Future<CartState?> fetch();

  /// Stores the cart after every change.
  Future<void> save(CartState cart);
}
