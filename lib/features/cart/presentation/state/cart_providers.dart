import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/cart_state.dart';

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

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
    state = CartState(lines: lines);
  }

  void clear() => state = const CartState();
}

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void toggle(String id) {
    final Set<String> next = <String>{...state};
    if (!next.remove(id)) {
      next.add(id);
    }
    state = next;
  }
}
