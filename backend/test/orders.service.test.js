'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const ordersService = require('../src/services/orders.service');
const { reset, store } = require('../src/repositories/store');

const DEMO = 'user-1';

test.afterEach(() => reset());

test('list adds the delivery fee to every order total', () => {
  const orders = ordersService.list(DEMO, {});
  assert.ok(orders.length > 0);
  for (const order of orders) {
    const subtotal = order.items.reduce((sum, item) => sum + item.unitPriceEgp * item.quantity, 0);
    assert.equal(order.subtotalEgp, subtotal);
    assert.equal(order.deliveryFeeEgp, 200);
    assert.equal(order.totalEgp, subtotal + 200);
  }
});

test('list keeps the past bucket to delivered orders only', () => {
  const past = ordersService.list(DEMO, { status: 'past' });
  const active = ordersService.list(DEMO, { status: 'active' });
  assert.ok(past.every((order) => order.status === 'delivered'));
  assert.ok(active.every((order) => order.status !== 'delivered'));
  assert.equal(past.length + active.length, ordersService.list(DEMO, {}).length);
});

test('byId refuses an unknown order with a 404 code', () => {
  assert.throws(
    () => ordersService.byId(DEMO, 'order-9999'),
    (error) => error.status === 404 && error.code === 'order_not_found',
  );
});

test('place derives the restaurant from the first dish and prices it from the catalog', () => {
  const order = ordersService.place(DEMO, {
    items: [{ dishId: 'margherita', size: 'Small', quantity: 2 }],
  });
  assert.equal(order.restaurant.id, 'pizza-31');
  assert.equal(order.subtotalEgp, 1280);
  assert.equal(order.totalEgp, 1480);
  assert.equal(order.status, 'preparing');
});

test('place refuses an account with no phone to call', () => {
  store.accounts[DEMO].profile.phone = '';
  assert.throws(
    () => ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 1 }] }),
    (error) => error.status === 400 && error.code === 'phone_required',
  );
  store.accounts[DEMO].profile.phone = '+213 550 12 34 56';
  assert.ok(ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 1 }] }));
});

test('a cart that names two restaurants is refused', () => {
  assert.throws(
    () =>
      ordersService.setCart(DEMO, [
        { dishId: 'margherita', size: 'Small', quantity: 1 },
        { dishId: 'grilled-chicken', size: 'Regular', quantity: 1 },
      ]),
    (error) => error.status === 400 && error.code === 'mixed_restaurant_cart',
  );
});

test('an order that mixes restaurants is refused instead of picking the first', () => {
  assert.throws(
    () =>
      ordersService.place(DEMO, {
        items: [
          { dishId: 'margherita', quantity: 1 },
          { dishId: 'grilled-chicken', quantity: 1 },
        ],
      }),
    (error) => error.status === 400 && error.code === 'mixed_restaurant_cart',
  );
});

test('an order naming another restaurant than its dishes is refused', () => {
  assert.throws(
    () =>
      ordersService.place(DEMO, {
        restaurantId: 'maison-grill',
        items: [{ dishId: 'margherita', quantity: 1 }],
      }),
    (error) => error.status === 400 && error.code === 'restaurant_mismatch',
  );
});

test('place refuses a dish that is not in the catalog', () => {
  assert.throws(
    () => ordersService.place(DEMO, { items: [{ dishId: 'not-a-dish', quantity: 1 }] }),
    (error) => error.status === 400 && error.code === 'dish_not_found',
  );
});

test('place refuses a restaurant that does not exist', () => {
  assert.throws(
    () =>
      ordersService.place(DEMO, {
        restaurantId: 'not-a-restaurant',
        items: [{ dishId: 'margherita', quantity: 1 }],
      }),
    (error) => error.status === 400 && error.code === 'restaurant_not_found',
  );
});

test('setCart prices the lines and clears them once an order is placed', () => {
  const cart = ordersService.setCart(DEMO, [{ dishId: 'margherita', size: 'Regular', quantity: 3 }]);
  assert.equal(cart.subtotalEgp, 1920);
  assert.equal(cart.totalEgp, 2120);
  assert.equal(cart.lines[0].name, 'Margherita');

  ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 1 }] });
  assert.deepEqual(ordersService.cart(DEMO).lines, []);
});

test('cart starts from the seeded picks and prices them from the catalog', () => {
  const cart = ordersService.cart(DEMO);
  assert.equal(cart.lines.length, 3);
  assert.equal(cart.subtotalEgp, 1810);
  assert.equal(cart.totalEgp, 2010);
  assert.equal(cart.restaurantId, 'pizza-31');
  assert.equal(cart.restaurantName, 'Pizza 31');
  assert.deepEqual(cart.lines[0], {
    dishId: 'margherita',
    restaurantId: 'pizza-31',
    name: 'Margherita',
    image: require('../src/config').publicBaseUrl + '/images/dishes/margherita.jpg',
    size: 'Small',
    variant: 'Classic',
    quantity: 1,
    unitPriceEgp: 640,
    originalUnitPriceEgp: 640,
    discountPercent: 0,
  });
});

test('a cart line carries the same image the dish endpoint returns', () => {
  const catalogService = require('../src/services/catalog.service');
  const cart = ordersService.setCart(DEMO, [{ dishId: 'margherita', quantity: 1 }]);
  assert.equal(cart.lines[0].image, catalogService.dish('margherita').image);
  assert.ok(cart.lines[0].image.endsWith('/images/dishes/margherita.jpg'), cart.lines[0].image);
});

test('a cart line rewrites a stored localhost image to the public origin', () => {
  store.dishes = store.dishes.map((dish) =>
    dish.id === 'margherita' ? { ...dish, image: 'http://localhost:8080/images/dishes/margherita.jpg' } : dish,
  );
  const cart = ordersService.setCart(DEMO, [{ dishId: 'margherita', quantity: 1 }]);
  assert.equal(
    cart.lines[0].image,
    require('../src/config').publicBaseUrl + '/images/dishes/margherita.jpg',
  );
});

test('a cart line whose dish has no image says null instead of a broken url', () => {
  store.dishes = store.dishes.map((dish) =>
    dish.id === 'margherita' ? { ...dish, image: undefined } : dish,
  );
  const cart = ordersService.setCart(DEMO, [{ dishId: 'margherita', quantity: 1 }]);
  assert.equal(cart.lines[0].image, null);
  assert.equal(cart.subtotalEgp, 640, 'the price is untouched by the missing photo');
});

test('an order line carries the same image the dish endpoint returns', () => {
  const catalogService = require('../src/services/catalog.service');
  const order = ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 1 }] });
  assert.equal(order.items[0].image, catalogService.dish('margherita').image);
  assert.ok(order.items[0].image.endsWith('/images/dishes/margherita.jpg'), order.items[0].image);
  assert.equal(order.items[0].unitPriceEgp, 640, 'the price is untouched');
});

test('a stored order from before the change still reads with an image', () => {
  const catalogService = require('../src/services/catalog.service');
  const stored = store.accounts[DEMO].orders.find((order) =>
    order.items.some((item) => item.dishId === 'margherita'),
  );
  assert.ok(stored, 'the seed holds an order with margherita');
  const storedItem = stored.items.find((item) => item.dishId === 'margherita');
  assert.ok(!('image' in storedItem), 'the stored row keeps no image of its own');

  const read = ordersService.byId(DEMO, stored.id);
  const readItem = read.items.find((item) => item.dishId === 'margherita');
  assert.equal(readItem.image, catalogService.dish('margherita').image);
  assert.ok(!('image' in storedItem), 'reading an order does not write to it');
});

test('an order line whose dish left the catalog says null instead of a dead url', () => {
  const order = ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 2 }] });
  store.dishes = store.dishes.filter((dish) => dish.id !== 'margherita');
  const read = ordersService.byId(DEMO, order.id);
  assert.equal(read.items[0].image, null);
  assert.equal(read.items[0].unitPriceEgp, 640);
  assert.equal(read.subtotalEgp, 1280);
});

test('setCart keeps the size and the variant the app sent', () => {
  const cart = ordersService.setCart(DEMO, [
    { dishId: 'grilled-chicken', size: 'Large', variant: 'Extra spicy', quantity: 2 },
  ]);
  assert.equal(cart.lines[0].size, 'Large');
  assert.equal(cart.lines[0].variant, 'Extra spicy');
  assert.equal(cart.lines[0].unitPriceEgp, 1350);
  assert.equal(cart.subtotalEgp, 2700);
  assert.equal(cart.totalEgp, 2900);
});

test('setCart refuses a dish that is not in the catalog', () => {
  assert.throws(
    () => ordersService.setCart(DEMO, [{ dishId: 'not-a-dish', quantity: 1 }]),
    (error) => error.status === 400 && error.code === 'dish_not_found',
  );
});

test('an empty cart costs nothing and carries no delivery fee', () => {
  const cart = ordersService.setCart(DEMO, []);
  assert.deepEqual(cart.lines, []);
  assert.equal(cart.subtotalEgp, 0);
  assert.equal(cart.totalEgp, 200);
});

test('a line whose dish left the catalog is dropped instead of breaking the cart', () => {
  ordersService.setCart(DEMO, [{ dishId: 'margherita', quantity: 1 }]);
  store.accounts[DEMO].cart = [{ dishId: 'gone-dish', size: 'Small', variant: '', quantity: 1 }];
  assert.deepEqual(ordersService.cart(DEMO).lines, []);
});

test('a 20% discount on 640 is 512 in the cart, the total and the order', () => {
  const { store } = require('../src/repositories/store');
  store.dishes = store.dishes.map((dish) =>
    dish.id === 'margherita' ? { ...dish, discountPercent: 20 } : dish,
  );

  const cart = ordersService.setCart(DEMO, [{ dishId: 'margherita', size: 'Small', quantity: 1 }]);
  assert.equal(cart.lines[0].unitPriceEgp, 512);
  assert.equal(cart.lines[0].originalUnitPriceEgp, 640);
  assert.equal(cart.lines[0].discountPercent, 20);
  assert.equal(cart.subtotalEgp, 512);
  assert.equal(cart.totalEgp, 712);

  const order = ordersService.place(DEMO, { items: [{ dishId: 'margherita', quantity: 2 }] });
  assert.equal(order.items[0].unitPriceEgp, 512);
  assert.equal(order.items[0].originalUnitPriceEgp, 640);
  assert.equal(order.items[0].discountPercent, 20);
  assert.equal(order.subtotalEgp, 1024);
  assert.equal(order.totalEgp, 1224);
});

test('a dish without a discount keeps its catalog price everywhere', () => {
  const dish = require('../src/services/catalog.service').dish('margherita');
  assert.equal(dish.discountPercent, 0);
  assert.equal(dish.finalPriceEgp, 640);
});

test('an order carries the address and the card it was placed with', () => {
  const order = ordersService.byId(DEMO, 'order-1832');
  assert.equal(order.address.label, 'Home');
  assert.equal(order.address.line, '24 El Nil Street, Mohandessin');
  assert.equal(order.paymentMethod.brand, 'Visa');
  assert.equal(order.paymentMethod.last4, '4242');
});

test('a placed order keeps the address and card the app chose', () => {
  const placed = ordersService.place(DEMO, {
    addressId: 'work',
    paymentMethodId: 'cash',
    items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }],
  });
  assert.equal(placed.address.id, 'work');
  assert.equal(placed.paymentMethod.id, 'cash');
});

test('setStatus moves an order to on the way and to delivered', () => {
  const order = ordersService.list(DEMO, {})[0];
  const moved = ordersService.setStatus(order.id, 'on_the_way');
  assert.equal(moved.status, 'on_the_way');
  assert.equal(ordersService.byId(DEMO, order.id).status, 'on_the_way');
  assert.equal(ordersService.setStatus(order.id, 'delivered').status, 'delivered');
});

test('setStatus refuses an order id that does not exist', () => {
  assert.throws(
    () => ordersService.setStatus('order-missing', 'delivered'),
    (error) => error.code === 'order_not_found',
  );
});

test('a shopper can cancel an order the kitchen has not sent out', () => {
  const placed = ordersService.place(DEMO, {
    items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }],
  });
  const cancelled = ordersService.cancel(DEMO, placed.id);
  assert.equal(cancelled.status, 'cancelled');

  const active = ordersService.list(DEMO, { status: 'active' });
  const past = ordersService.list(DEMO, { status: 'past' });
  assert.ok(!active.some((order) => order.id === placed.id));
  assert.ok(past.some((order) => order.id === placed.id));
});

test('an order that already went out cannot be cancelled', () => {
  const placed = ordersService.place(DEMO, {
    items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }],
  });
  ordersService.setStatus(placed.id, 'on_the_way');
  assert.throws(
    () => ordersService.cancel(DEMO, placed.id),
    (error) => error.code === 'order_not_cancellable' && error.status === 409,
  );
});

test('cancelling the order of another account is a 404, not a cancel', () => {
  const placed = ordersService.place(DEMO, {
    items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }],
  });
  assert.throws(
    () => ordersService.cancel('user-2', placed.id),
    (error) => error.status === 404,
  );
  assert.equal(ordersService.byId(DEMO, placed.id).status, 'preparing');
});
