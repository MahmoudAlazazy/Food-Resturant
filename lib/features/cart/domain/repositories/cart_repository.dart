import '../cart_state.dart';

/// Source of the cart's starting content and its delivery fee.
abstract interface class CartRepository {
  List<CartLine> initialLines();

  int deliveryFeeDzd();
}
