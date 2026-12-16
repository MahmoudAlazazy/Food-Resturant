import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';
import 'package:madar_food/features/cart/domain/cart_state.dart';
import 'package:madar_food/features/cart/domain/repositories/cart_repository.dart';
import 'package:madar_food/features/cart/presentation/state/cart_providers.dart';

class _FakeCart implements CartRepository {
  _FakeCart(this.stored);

  CartState? stored;

  @override
  Future<CartState?> fetch() async => stored;

  @override
  Future<void> save(CartState cart) async => stored = cart;
}

const CartLine _pizza = CartLine(
  dishId: 'margherita',
  restaurantId: 'pizza-31',
  name: 'Margherita',
  image: 'margherita',
  sizeLabel: 'Small',
  variantLabel: '',
  unitPriceEgp: 640,
  quantity: 1,
);

const CartLine _grill = CartLine(
  dishId: 'grilled-chicken',
  restaurantId: 'maison-grill',
  name: 'Grilled Chicken',
  image: 'grilled-chicken',
  sizeLabel: 'Regular',
  variantLabel: '',
  unitPriceEgp: 1350,
  quantity: 1,
);

ProviderContainer _container(CartState stored) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      cartRepositoryProvider.overrideWithValue(_FakeCart(stored)),
      signedInProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('a dish from another restaurant does not join the cart', () async {
    final ProviderContainer container = _container(
      const CartState(
        lines: <CartLine>[_pizza],
        deliveryFeeEgp: 200,
        restaurantId: 'pizza-31',
        restaurantName: 'Pizza 31',
      ),
    );
    await container.read(cartProvider.future);

    final bool added = container.read(cartProvider.notifier).add(_grill);

    expect(added, isFalse);
    final CartState cart = container.read(cartProvider).value!;
    expect(cart.lines.length, 1);
    expect(cart.restaurantId, 'pizza-31');
  });

  test('starting a new cart drops the old dishes', () async {
    final ProviderContainer container = _container(
      const CartState(
        lines: <CartLine>[_pizza],
        deliveryFeeEgp: 200,
        restaurantId: 'pizza-31',
        restaurantName: 'Pizza 31',
      ),
    );
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).replaceWith(_grill);

    final CartState cart = container.read(cartProvider).value!;
    expect(
      cart.lines.map((CartLine line) => line.dishId),
      <String>['grilled-chicken'],
    );
    expect(cart.restaurantId, 'maison-grill');
  });

  test('the same restaurant keeps adding to one cart', () async {
    final ProviderContainer container = _container(
      const CartState(
        lines: <CartLine>[_pizza],
        deliveryFeeEgp: 200,
        restaurantId: 'pizza-31',
      ),
    );
    await container.read(cartProvider.future);

    final bool added = container.read(cartProvider.notifier).add(
          const CartLine(
            dishId: 'garlic-bread',
            restaurantId: 'pizza-31',
            name: 'Garlic Bread',
            image: 'garlic-bread',
            sizeLabel: '',
            variantLabel: '',
            unitPriceEgp: 180,
            quantity: 1,
          ),
        );

    expect(added, isTrue);
    expect(container.read(cartProvider).value!.lines.length, 2);
  });

  test('an emptied cart forgets its restaurant', () async {
    final ProviderContainer container = _container(
      const CartState(
        lines: <CartLine>[_pizza],
        deliveryFeeEgp: 200,
        restaurantId: 'pizza-31',
      ),
    );
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).remove('margherita', 'Small');

    expect(container.read(cartProvider).value!.restaurantId, isEmpty);
  });
}
