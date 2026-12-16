import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../domain/cart_state.dart';
import '../../domain/repositories/cart_repository.dart';

/// The cart lives on the API, so it survives a reload.
final cartProvider = AsyncNotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

/// The cart for widgets that only need a count: empty until the first load
/// lands, which is what the badge shows while the request runs.
final cartValueProvider = Provider<CartState>(
  (ref) => ref.watch(cartProvider).value ?? const CartState(),
);

class CartNotifier extends AsyncNotifier<CartState> {
  @override
  Future<CartState> build() async {
    final CartRepository repository = ref.watch(cartRepositoryProvider);
    // Nothing to fetch before a session exists, and the cart belongs to it.
    if (!ref.watch(signedInProvider)) {
      return const CartState();
    }
    return await repository.fetch() ?? const CartState();
  }

  void add(CartLine line) {
    final List<CartLine> lines = <CartLine>[..._current.lines];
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
    _commit(CartState(lines: lines, deliveryFeeEgp: _current.deliveryFeeEgp));
  }

  /// Puts every line of a past order back in the cart with one write.
  void addAll(List<CartLine> incoming) {
    if (incoming.isEmpty) {
      return;
    }
    final List<CartLine> lines = <CartLine>[..._current.lines];
    for (final CartLine line in incoming) {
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
    }
    _commit(CartState(lines: lines, deliveryFeeEgp: _current.deliveryFeeEgp));
  }

  void increment(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, 1);
  }

  void decrement(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, -1);
  }

  void remove(String dishId, String sizeLabel) {
    _commit(
      CartState(
        lines: _current.lines
            .where(
              (CartLine line) =>
                  line.dishId != dishId || line.sizeLabel != sizeLabel,
            )
            .toList(),
        deliveryFeeEgp: _current.deliveryFeeEgp,
      ),
    );
  }

  void clear() => _commit(CartState(deliveryFeeEgp: _current.deliveryFeeEgp));

  CartState get _current => state.value ?? const CartState();

  void _update(String dishId, String sizeLabel, int delta) {
    final int index = _current.lines.indexWhere(
      (CartLine line) => line.dishId == dishId && line.sizeLabel == sizeLabel,
    );
    if (index == -1) {
      return;
    }
    final List<CartLine> lines = <CartLine>[..._current.lines];
    final int quantity = lines[index].quantity + delta;
    if (quantity <= 0) {
      lines.removeAt(index);
    } else {
      lines[index] = lines[index].copyWith(quantity: quantity);
    }
    _commit(CartState(lines: lines, deliveryFeeEgp: _current.deliveryFeeEgp));
  }

  /// Shows the change at once and writes it back without blocking the tap.
  void _commit(CartState next) {
    state = AsyncData<CartState>(next);
    _persist(next);
  }

  /// A failed write leaves the cart on screen; the next change writes the
  /// whole cart again, and the server stays the source of truth on reload.
  Future<void> _persist(CartState cart) async {
    try {
      await ref.read(cartRepositoryProvider).save(cart);
    } on DataFailure {
      return;
    }
  }
}
