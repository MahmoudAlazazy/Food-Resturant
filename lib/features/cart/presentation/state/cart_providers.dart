import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/local_cart_repository.dart';
import '../../domain/cart_state.dart';
import '../../domain/repositories/cart_repository.dart';

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => const LocalCartRepository(),
);

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() {
    final CartRepository repository = ref.watch(cartRepositoryProvider);
    return CartState(
      lines: repository.initialLines(),
      deliveryFeeDzd: repository.deliveryFeeDzd(),
    );
  }

  void add(CartLine line) {
    final List<CartLine> lines = <CartLine>[...state.lines];
    final int index = lines.indexWhere(
      (CartLine item) =>
          item.dishId == line.dishId && item.sizeLabel == line.sizeLabel,
    );
    if (index == -1) {
      lines.add(line);
    } else {
      lines[index] = lines[index].copyWith(
        quantity: lines[index].quantity + line.quantity,
      );
    }
    state = CartState(lines: lines, deliveryFeeDzd: state.deliveryFeeDzd);
  }

  void increment(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, 1);
  }

  void decrement(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, -1);
  }

  void remove(String dishId, String sizeLabel) {
    state = CartState(
      lines: state.lines
          .where(
            (CartLine line) =>
                line.dishId != dishId || line.sizeLabel != sizeLabel,
          )
          .toList(),
      deliveryFeeDzd: state.deliveryFeeDzd,
    );
  }

  void clear() => state = CartState(deliveryFeeDzd: state.deliveryFeeDzd);

  void _update(String dishId, String sizeLabel, int delta) {
    final int index = state.lines.indexWhere(
      (CartLine line) => line.dishId == dishId && line.sizeLabel == sizeLabel,
    );
    if (index == -1) {
      return;
    }
    final List<CartLine> lines = <CartLine>[...state.lines];
    final int quantity = lines[index].quantity + delta;
    if (quantity <= 0) {
      lines.removeAt(index);
    } else {
      lines[index] = lines[index].copyWith(quantity: quantity);
    }
    state = CartState(lines: lines, deliveryFeeDzd: state.deliveryFeeDzd);
  }
}
