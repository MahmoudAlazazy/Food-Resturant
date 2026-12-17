'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const { reset } = require('../src/repositories/store');
const merchantSeed = require('../src/services/merchantSeed.service');
const demoOrders = require('../src/services/demoOrders.service');
const ordersRepository = require('../src/repositories/orders.repository');
const ordersService = require('../src/services/orders.service');
const catalogRepository = require('../src/repositories/catalog.repository');

const demoOrdersOf = () =>
  ordersRepository.allForAdmin().filter(({ order }) => order.id.startsWith('order-17'));

test('the demo order book lands once, on the four merchant restaurants', () => {
  reset();
  merchantSeed.seed();

  const first = demoOrders.seedIfEmpty();
  assert.equal(first.skipped, false);
  assert.equal(first.orders, 12);
  assert.equal(demoOrdersOf().length, 12);

  // A second boot never duplicates them.
  const second = demoOrders.seedIfEmpty();
  assert.equal(second.skipped, true);
  assert.equal(demoOrdersOf().length, 12);

  const rows = demoOrdersOf();
  const restaurants = new Set(rows.map(({ order }) => order.restaurantId));
  assert.equal(restaurants.size, 4, 'spread over the four merchants');
  const delivered = rows.filter(({ order }) => order.status === 'delivered');
  assert.ok(delivered.length >= 9, 'most of them are delivered');
  assert.ok(rows.some(({ order }) => order.status === 'preparing'));
  assert.ok(rows.some(({ order }) => order.status === 'on_the_way'));
  assert.ok(rows.some(({ order }) => order.paymentMethodId === 'cash'));
  assert.ok(rows.some(({ order }) => order.paymentMethodId === 'card-1'));

  for (const { order } of rows) {
    assert.ok(order.items.length >= 1, order.id);
    assert.ok(order.items.every((item) => item.name && item.unitPriceEgp > 0), order.id);
    const age = Date.now() - Date.parse(order.placedAt);
    assert.ok(age > 0 && age < 8 * 24 * 3600 * 1000, `${order.id} sits inside the last week`);
  }

  // The dashboard totals read them as money, not as empty rows.
  const past = ordersService.list('user-1', { status: 'past' });
  assert.ok(past.length >= 10);
  assert.ok(past.every((order) => order.totalEgp > order.subtotalEgp - 1));
});

test('a real order on a merchant restaurant keeps the demo book out', () => {
  reset();
  merchantSeed.seed();
  const dish = catalogRepository
    .dishes()
    .find((row) => row.restaurantId === 'restaurant-owner-1');
  ordersService.place('user-1', { items: [{ dishId: dish.id, quantity: 1 }] });

  const result = demoOrders.seedIfEmpty();
  assert.equal(result.skipped, true);
  assert.equal(demoOrdersOf().length, 0);
});
