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
    // The cart belongs to the shopper who is signed in, so another account
    // never sees the previous one's lines.
    if (!ref.watch(signedInProvider) ||
        ref.watch(sessionUserProvider)?.email == null) {
      return const CartState();
    }
    return await repository.fetch() ?? const CartState();
  }

  /// Adds a dish. Returns false when the cart already holds dishes from
  /// another restaurant, so the screen can ask before starting a new cart.
  bool add(CartLine line) {
    if (_wouldMix(line)) {
      return false;
    }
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
    _commit(_next(lines, restaurantId: _restaurantOf(line)));
    return true;
  }

  /// Throws the old cart away and starts again with this one dish.
  void replaceWith(CartLine line) {
    _commit(
      CartState(
        lines: <CartLine>[line],
        deliveryFeeEgp: _current.deliveryFeeEgp,
        restaurantId: line.restaurantId,
        restaurantName: _current.restaurantName,
      ),
    );
  }

  /// True when adding this line would put two kitchens in one order.
  bool _wouldMix(CartLine line) {
    final String current = _current.restaurantId;
    return current.isNotEmpty &&
        line.restaurantId.isNotEmpty &&
        current != line.restaurantId;
  }

  String _restaurantOf(CartLine line) => _current.restaurantId.isNotEmpty
      ? _current.restaurantId
      : line.restaurantId;

  /// Puts every line of a past order back in the cart with one write.
  void addAll(List<CartLine> incoming) {
    if (incoming.isEmpty) {
      return;
    }
    // Ordering again is a fresh start: the old cart goes if it came from
    // another restaurant.
    final bool otherRestaurant = incoming.first.restaurantId.isNotEmpty &&
        _current.restaurantId.isNotEmpty &&
        incoming.first.restaurantId != _current.restaurantId;
    final List<CartLine> lines = <CartLine>[
      if (!otherRestaurant) ..._current.lines,
    ];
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
    _commit(_next(lines, restaurantId: incoming.first.restaurantId));
  }

  void increment(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, 1);
  }

  void decrement(String dishId, String sizeLabel) {
    _update(dishId, sizeLabel, -1);
  }

  void remove(String dishId, String sizeLabel) {
    _commit(
      _next(
        _current.lines
            .where(
              (CartLine line) =>
                  line.dishId != dishId || line.sizeLabel != sizeLabel,
            )
            .toList(),
      ),
    );
  }

  void clear() => _commit(CartState(deliveryFeeEgp: _current.deliveryFeeEgp));

  /// The next cart state, keeping the restaurant it already belongs to.
  CartState _next(List<CartLine> lines, {String? restaurantId}) {
    if (lines.isEmpty) {
      return CartState(deliveryFeeEgp: _current.deliveryFeeEgp);
    }
    return CartState(
      lines: lines,
      deliveryFeeEgp: _current.deliveryFeeEgp,
      restaurantId: restaurantId ?? _current.restaurantId,
      restaurantName: _current.restaurantName,
    );
  }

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
    _commit(_next(lines));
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
