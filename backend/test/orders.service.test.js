'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const ordersService = require('../src/services/orders.service');
const { reset } = require('../src/repositories/store');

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
