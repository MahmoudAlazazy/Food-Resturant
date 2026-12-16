'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const ordersService = require('../src/services/orders.service');
const { reset, store } = require('../src/repositories/store');

test.afterEach(() => reset());

test('list adds the delivery fee to every order total', () => {
  const orders = ordersService.list({});
  assert.ok(orders.length > 0);
  for (const order of orders) {
    const subtotal = order.items.reduce((sum, item) => sum + item.unitPriceDzd * item.quantity, 0);
    assert.equal(order.subtotalDzd, subtotal);
    assert.equal(order.deliveryFeeDzd, 200);
    assert.equal(order.totalDzd, subtotal + 200);
  }
});

test('list keeps the past bucket to delivered orders only', () => {
  const past = ordersService.list({ status: 'past' });
  const active = ordersService.list({ status: 'active' });
  assert.ok(past.every((order) => order.status === 'delivered'));
  assert.ok(active.every((order) => order.status !== 'delivered'));
  assert.equal(past.length + active.length, ordersService.list({}).length);
});

test('byId refuses an unknown order with a 404 code', () => {
  assert.throws(
    () => ordersService.byId('order-9999'),
    (error) => error.status === 404 && error.code === 'order_not_found',
  );
});

test('place derives the restaurant from the first dish and prices it from the catalog', () => {
  const order = ordersService.place({
    items: [{ dishId: 'margherita', size: 'Small', quantity: 2 }],
  });
  assert.equal(order.restaurant.id, 'pizza-31');
  assert.equal(order.subtotalDzd, 1280);
  assert.equal(order.totalDzd, 1480);
  assert.equal(order.status, 'preparing');
});

test('place refuses a dish that is not in the catalog', () => {
  assert.throws(
    () => ordersService.place({ items: [{ dishId: 'not-a-dish', quantity: 1 }] }),
    (error) => error.status === 400 && error.code === 'dish_not_found',
  );
});

test('place refuses a restaurant that does not exist', () => {
  assert.throws(
    () =>
      ordersService.place({
        restaurantId: 'not-a-restaurant',
        items: [{ dishId: 'margherita', quantity: 1 }],
      }),
    (error) => error.status === 400 && error.code === 'restaurant_not_found',
  );
});

test('setCart prices the lines and clears them once an order is placed', () => {
  const cart = ordersService.setCart([{ dishId: 'margherita', size: 'Regular', quantity: 3 }]);
  assert.equal(cart.subtotalDzd, 1920);
  assert.equal(cart.totalDzd, 2120);
  assert.equal(cart.lines[0].name, 'Margherita');

  ordersService.place({ items: [{ dishId: 'margherita', quantity: 1 }] });
  assert.deepEqual(ordersService.cart().lines, []);
});

test('cart starts from the seeded picks and prices them from the catalog', () => {
  const cart = ordersService.cart();
  assert.equal(cart.lines.length, 3);
  assert.equal(cart.subtotalDzd, 2810);
  assert.equal(cart.totalDzd, 3010);
  assert.deepEqual(cart.lines[0], {
    dishId: 'margherita',
    name: 'Margherita',
    size: 'Small',
    variant: 'Classic',
    quantity: 1,
    unitPriceDzd: 640,
  });
});

test('setCart keeps the size and the variant the app sent', () => {
  const cart = ordersService.setCart([
    { dishId: 'grilled-chicken', size: 'Large', variant: 'Extra spicy', quantity: 2 },
  ]);
  assert.equal(cart.lines[0].size, 'Large');
  assert.equal(cart.lines[0].variant, 'Extra spicy');
  assert.equal(cart.lines[0].unitPriceDzd, 1350);
  assert.equal(cart.subtotalDzd, 2700);
  assert.equal(cart.totalDzd, 2900);
});

test('setCart refuses a dish that is not in the catalog', () => {
  assert.throws(
    () => ordersService.setCart([{ dishId: 'not-a-dish', quantity: 1 }]),
    (error) => error.status === 400 && error.code === 'dish_not_found',
  );
});

test('an empty cart costs nothing and carries no delivery fee', () => {
  const cart = ordersService.setCart([]);
  assert.deepEqual(cart.lines, []);
  assert.equal(cart.subtotalDzd, 0);
  assert.equal(cart.totalDzd, 200);
});

test('a line whose dish left the catalog is dropped instead of breaking the cart', () => {
  ordersService.setCart([{ dishId: 'margherita', quantity: 1 }]);
  store.cart = [{ dishId: 'gone-dish', size: 'Small', variant: '', quantity: 1 }];
  assert.deepEqual(ordersService.cart().lines, []);
});
