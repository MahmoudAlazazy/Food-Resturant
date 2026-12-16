import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';
import 'package:madar_food/features/cart/domain/cart_state.dart';
import 'package:madar_food/features/cart/domain/repositories/cart_repository.dart';
import 'package:madar_food/features/cart/presentation/state/cart_providers.dart';

/// Stands in for the API cart and records every write.
class FakeCartRepository implements CartRepository {
  FakeCartRepository({this.stored});

  CartState? stored;
  final List<List<CartLine>> writes = <List<CartLine>>[];

  @override
  Future<CartState?> fetch() async => stored;

  @override
  Future<void> save(CartState cart) async {
    writes.add(cart.lines);
    stored = cart;
  }
}

const CartLine margherita = CartLine(
  dishId: 'margherita',
  name: 'Margherita',
  image: 'margherita',
  sizeLabel: 'Small',
  variantLabel: 'Classic',
  unitPriceEgp: 640,
  quantity: 1,
);

const CartLine shawarma = CartLine(
  dishId: 'chicken-shawarma',
  name: 'Chicken Shawarma',
  image: 'chicken-shawarma',
  sizeLabel: '',
  variantLabel: 'Classic',
  unitPriceEgp: 820,
  quantity: 1,
);

ProviderContainer containerWith(FakeCartRepository repository) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      cartRepositoryProvider.overrideWithValue(repository),
      // The cart belongs to a signed in account.
      signedInProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('the cart opens with the lines the server kept', () async {
    final FakeCartRepository repository = FakeCartRepository(
      stored: const CartState(
        lines: <CartLine>[margherita, shawarma],
        deliveryFeeEgp: 200,
      ),
    );
    final ProviderContainer container = containerWith(repository);

    final CartState cart = await container.read(cartProvider.future);

    expect(cart.lines.length, 2);
    expect(cart.subtotalEgp, 1460);
    expect(cart.totalEgp, 1660);
  });

  test('a server with an empty cart opens an empty cart', () async {
    final ProviderContainer container = containerWith(FakeCartRepository());

    final CartState cart = await container.read(cartProvider.future);

    expect(cart.isEmpty, isTrue);
    expect(container.read(cartValueProvider).itemCount, 0);
  });

  test('adding a dish shows it at once and writes the cart back', () async {
    final FakeCartRepository repository = FakeCartRepository();
    final ProviderContainer container = containerWith(repository);
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).add(margherita);

    expect(container.read(cartValueProvider).itemCount, 1);
    await pumpEventQueue();
    expect(repository.writes.single.single.dishId, 'margherita');
    expect(repository.writes.single.single.quantity, 1);
  });

  test('adding the same dish and size again counts it instead of repeating it', () async {
    final FakeCartRepository repository = FakeCartRepository();
    final ProviderContainer container = containerWith(repository);
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).add(margherita);
    container.read(cartProvider.notifier).add(margherita);

    final CartState cart = container.read(cartValueProvider);
    expect(cart.lines.length, 1);
    expect(cart.lines.single.quantity, 2);
    expect(cart.subtotalEgp, 1280);
  });

  test('the last decrement removes the line and stores the smaller cart', () async {
    final FakeCartRepository repository = FakeCartRepository(
      stored: const CartState(
        lines: <CartLine>[margherita, shawarma],
        deliveryFeeEgp: 200,
      ),
    );
    final ProviderContainer container = containerWith(repository);
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).decrement('margherita', 'Small');

    expect(container.read(cartValueProvider).lines.single.dishId, 'chicken-shawarma');
    await pumpEventQueue();
    expect(repository.writes.last.single.dishId, 'chicken-shawarma');
  });

  test('clearing the cart keeps the delivery fee and stores an empty cart', () async {
    final FakeCartRepository repository = FakeCartRepository(
      stored: const CartState(
        lines: <CartLine>[margherita],
        deliveryFeeEgp: 200,
      ),
    );
    final ProviderContainer container = containerWith(repository);
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).clear();

    final CartState cart = container.read(cartValueProvider);
    expect(cart.isEmpty, isTrue);
    expect(cart.deliveryFeeEgp, 200);
    await pumpEventQueue();
    expect(repository.writes.last, isEmpty);
  });

  test('a repeated order merges into the cart in one write', () async {
    final FakeCartRepository repository = FakeCartRepository(
      stored: const CartState(lines: <CartLine>[margherita]),
    );
    final ProviderContainer container = containerWith(repository);
    await container.read(cartProvider.future);

    container.read(cartProvider.notifier).addAll(<CartLine>[
      const CartLine(
        dishId: 'margherita',
        name: 'Margherita',
        image: 'margherita',
        sizeLabel: 'Small',
        variantLabel: 'Classic',
        unitPriceEgp: 640,
        quantity: 2,
      ),
      shawarma,
    ]);

    final CartState cart = container.read(cartProvider).requireValue;
    expect(repository.writes, hasLength(1));
    expect(cart.lines, hasLength(2));
    expect(cart.lines.first.quantity, 3);
    expect(cart.lines.last.dishId, 'chicken-shawarma');
  });
}
