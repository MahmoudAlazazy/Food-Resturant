import '../../domain/cart_state.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/local_cart_data.dart';

/// Serves the cart from the bundled design data.
class LocalCartRepository implements CartRepository {
  const LocalCartRepository();

  @override
  List<CartLine> initialLines() => LocalCartData.lines;

  @override
  int deliveryFeeDzd() => LocalCartData.deliveryFeeDzd;
}
