'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const orders = require('../src/services/orders.service');
const { reset } = require('../src/repositories/store');

let server;
let base;
let SESSION;
let OTHER;
let DISH;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

async function signUp(restaurantName, email) {
  const response = await fetch(`${base}/api/restaurant/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ restaurantName, email, password: 'test-password-123' }),
  });
  const payload = await response.json();
  return payload.data.token;
}

test.beforeEach(async () => {
  reset();
  SESSION = await signUp('Kitchen One', 'one@test.local');
  OTHER = await signUp('Kitchen Two', 'two@test.local');
  // The merchant's own product, so an order can be placed on it by the shopper.
  const created = await fetch(`${base}/api/restaurant/products`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: `Bearer ${SESSION}` },
    body: JSON.stringify({ id: 'kitchen-one-dish', name: 'Kitchen One Dish', categoryId: 'cat-pizza', priceEgp: 300 }),
  });
  const payload = await created.json();
  DISH = payload.data;
});

async function get(path, token = SESSION) {
  const headers = token ? { authorization: `Bearer ${token}` } : {};
  const response = await fetch(`${base}${path}`, { headers });
  return { status: response.status, headers: response.headers, body: await response.json() };
}

const place = (quantity = 1) => orders.place('user-1', { items: [{ dishId: DISH.id, quantity }] });

test('order routes reject a request without a merchant session', async () => {
  for (const path of ['/api/restaurant/orders', `/api/restaurant/orders/order-1832`, '/api/restaurant/stats']) {
    assert.equal((await get(path, null)).status, 401, path);
  }
});

test('the merchant sees only its own orders, with the customer the dashboard shows', async () => {
  const placed = place(2);
  const list = await get('/api/restaurant/orders');
  assert.equal(list.status, 200);
  assert.equal(list.headers.get('cache-control'), 'no-store');
  assert.equal(list.body.data.total, 1);
  assert.equal(list.body.data.items[0].orderNumber, placed.id);
  assert.equal(list.body.data.items[0].customerName, 'Ahmed Mostafa');
  assert.equal(list.body.data.items[0].customerPhone, '+20 100 123 4567');
  assert.match(list.body.data.items[0].deliveryAddress, /Home/);

  // The other merchant runs a different restaurant and sees nothing of it.
  const other = await get('/api/restaurant/orders', OTHER);
  assert.equal(other.body.data.total, 0);
  assert.equal((await get(`/api/restaurant/orders/${placed.id}`, OTHER)).status, 404);
});

test('the order detail never leaks the account behind it', async () => {
  const placed = place();
  const detail = await get(`/api/restaurant/orders/${placed.id}`);
  assert.equal(detail.status, 200);
  for (const field of ['userId', 'address', 'addressId', 'paymentMethod', 'paymentMethodId', 'email', 'phone']) {
    assert.equal(detail.body.data[field], undefined, field);
  }
  assert.equal(detail.body.data.items[0].name, 'Kitchen One Dish');
});

test('the merchant moves an order along, and a foreign order is not found', async () => {
  const placed = place();
  const moved = await fetch(`${base}/api/restaurant/orders/${placed.id}/status`, {
    method: 'PATCH',
    headers: { 'content-type': 'application/json', authorization: `Bearer ${SESSION}` },
    body: JSON.stringify({ status: 'on_the_way' }),
  });
  assert.equal(moved.status, 200);
  assert.equal((await moved.json()).data.status, 'on_the_way');

  const foreign = await fetch(`${base}/api/restaurant/orders/${placed.id}/status`, {
    method: 'PATCH',
    headers: { 'content-type': 'application/json', authorization: `Bearer ${OTHER}` },
    body: JSON.stringify({ status: 'delivered' }),
  });
  assert.equal(foreign.status, 404);
});

test('stats count only this restaurant and only delivered food', async () => {
  const first = place(3);
  const before = (await get('/api/restaurant/stats')).body.data;
  assert.deepEqual(before.counts, { preparing: 1, on_the_way: 0, delivered: 0 });
  assert.equal(before.orderCount, 1);
  assert.equal(before.revenueEgp, 0);

  orders.setStatus(first.id, 'delivered');
  const after = (await get('/api/restaurant/stats')).body.data;
  assert.equal(after.counts.delivered, 1);
  assert.equal(after.revenueEgp, 900);
  assert.deepEqual(after.topDishes[0], {
    dishId: 'kitchen-one-dish',
    name: 'Kitchen One Dish',
    quantity: 3,
    revenueEgp: 900,
  });

  const other = (await get('/api/restaurant/stats', OTHER)).body.data;
  assert.equal(other.orderCount, 0);
});

test('the docs describe four surfaces, the owner panel among them', async () => {
  const { body } = await get('/docs.json', null);
  assert.deepEqual(
    body.tags.map((tag) => tag.name),
    ['Auth', 'User', 'Restaurant', 'Uploads', 'Admin'],
  );
  const paths = Object.keys(body.paths);
  const adminPaths = paths.filter((path) => path.includes('/admin'));
  assert.ok(adminPaths.length >= 4, 'the owner panel is documented');
  // Everything except signing in needs the owner token.
  for (const path of adminPaths) {
    if (path === '/api/admin/auth/login') continue;
    const entry = body.paths[path];
    const operation = entry.get ?? entry.patch ?? entry.post ?? entry.delete;
    assert.deepEqual(operation.security, [{ BearerAuth: [] }], path);
  }
  assert.deepEqual(body.paths['/api/restaurant/orders'].get.security, [{ BearerAuth: [] }]);
  assert.deepEqual(body.paths['/api/user/orders'].get.security, [{ BearerAuth: [] }]);
  assert.equal(body.paths['/api/user/restaurants'].get.security, undefined);
});
