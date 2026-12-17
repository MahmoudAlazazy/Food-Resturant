'use strict';

process.env.JWT_SECRET = 'test-secret';
// The public origin every image url must resolve from.
process.env.PUBLIC_BASE_URL = 'https://madar-food-api.onrender.com';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const passwordService = require('../src/services/password.service');
process.env.ADMIN_EMAIL = 'owner@madar.food';
process.env.ADMIN_PASSWORD_HASH = passwordService.hash('owner-test-password');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');

let server;
let base;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(() => reset());

const call = async (method, path, { body, token } = {}) => {
  const headers = { 'content-type': 'application/json' };
  if (token) headers.authorization = `Bearer ${token}`;
  const response = await fetch(`${base}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, body: text ? JSON.parse(text) : null };
};

const signIn = async () => {
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'owner-test-password' },
  });
  return response.body.data.token;
};

test('the owner signs in and gets a token naming the owner', async () => {
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'owner-test-password' },
  });
  assert.equal(response.status, 200);
  assert.equal(response.body.data.owner.email, 'owner@madar.food');
  assert.ok(response.body.data.token);
});

test('a wrong password is refused with invalid_credentials', async () => {
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'not-the-password' },
  });
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'invalid_credentials');
});

test('a shopper token cannot reach the admin surface', async () => {
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const token = shopper.body?.data?.token;
  assert.ok(token, 'the seeded shopper can sign in');
  const response = await call('GET', '/api/admin/stats', { token });
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'token_invalid');
});

test('stats needs a token', async () => {
  const response = await call('GET', '/api/admin/stats');
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'token_missing');
});

test('stats counts the rows the database holds', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/stats', { token });
  assert.equal(response.status, 200);
  const stats = response.body.data;
  assert.ok(stats.merchants.total > 0);
  assert.equal(stats.merchants.total, stats.merchants.active + stats.merchants.suspended);
  assert.ok(stats.customers.total > 0);
  assert.equal(stats.orders.total, 3, 'the three orders the seed ships with');
  assert.equal(stats.reviews.total, 0, 'a fresh store has no reviews');
  assert.equal(stats.governorates.length, 27, 'all 27 governorates, zero included');
  const counts = stats.governorates.map((row) => row.count);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a), 'sorted by count desc');
  assert.ok(Array.isArray(stats.topMerchants));
  assert.ok(stats.topMerchants.length <= 6);
});

test('the merchant list is paged, filtered and sorted', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/merchants?pageSize=5&sort=reviews', { token });
  assert.equal(response.status, 200);
  assert.equal(response.body.data.length, 5);
  assert.ok(response.body.meta.total > 5);
  const counts = response.body.data.map((row) => row.reviewCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok(row.id && row.name);
    assert.ok(['active', 'suspended'].includes(row.status));
  }
});

test('an impossible page size or sort is a 400', async () => {
  const token = await signIn();
  const tooBig = await call('GET', '/api/admin/merchants?pageSize=500', { token });
  assert.equal(tooBig.status, 400);
  assert.equal(tooBig.body.error.code, 'validation_failed');
  const badSort = await call('GET', '/api/admin/merchants?sort=whatever', { token });
  assert.equal(badSort.status, 400);
});

test('suspending a merchant persists, shows in the public payload and blocks orders', async () => {
  const token = await signIn();
  const list = await call('GET', '/api/admin/merchants?pageSize=1', { token });
  const merchant = list.body.data[0];

  const suspended = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(suspended.status, 200);
  assert.equal(suspended.body.data.status, 'suspended');
  assert.ok(suspended.body.data.suspendedAt);

  // idempotent
  const again = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(again.status, 200);

  const publicRow = await call('GET', `/api/user/restaurants/${merchant.id}`);
  const payload = publicRow.body.data ?? publicRow.body;
  assert.equal(payload.suspended, true, 'the shopper app can grey it out');

  const filtered = await call('GET', '/api/admin/merchants?status=suspended', { token });
  assert.equal(filtered.body.meta.total, 1);

  const restored = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'active' },
  });
  assert.equal(restored.body.data.status, 'active');
  assert.equal(restored.body.data.suspendedAt, null);
});

test('suspending an unknown merchant is a 404', async () => {
  const token = await signIn();
  const response = await call('PATCH', '/api/admin/merchants/nope', {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(response.status, 404);
  assert.equal(response.body.error.code, 'merchant_not_found');
});

test('the customer list carries the order count and joined date', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/customers?pageSize=5&sort=orders', { token });
  assert.equal(response.status, 200);
  assert.ok(response.body.data.length >= 1 && response.body.data.length <= 5);
  assert.ok(response.body.meta.total >= 1);
  const counts = response.body.data.map((row) => row.ordersCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok('joinedAt' in row);
    assert.ok('email' in row);
  }
});

test('search folds Arabic letters and ignores phone spacing', async () => {
  const text = require('../src/domain/text');
  assert.equal(text.normalize('مشويات'), text.normalize('مشويّات'));
  assert.equal(text.normalize('أحمد'), text.normalize('احمد'));
  assert.equal(text.normalize('قهوة'), text.normalize('قهوه'));
  assert.ok(text.matches('010 1234', ['01012345678']));
  assert.ok(text.matches('مشويات', ['مشويات الأمانة']));
  assert.equal(text.matches('بيتزا', ['مشويات الأمانة']), false);
});

test('an order against a suspended merchant is refused with 403', async () => {
  const token = await signIn();
  const list = await call('GET', '/api/admin/merchants?pageSize=1&sort=reviews', { token });
  const merchantId = list.body.data[0].id;
  const menu = await call('GET', `/api/user/dishes?restaurantId=${merchantId}&pageSize=1`);
  const dish = menu.body.data[0];

  // a shopper with a phone can order while the merchant is open
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const shopperToken = shopper.body.data.token;
  await call('PATCH', '/api/auth/me', { token: shopperToken, body: { phone: '01012345678' } });
  const address = await call('POST', '/api/user/addresses', {
    token: shopperToken,
    body: { label: 'home', line1: '1 Nile Street', city: 'Cairo', phone: '01012345678' },
  });
  const addressId = (address.body.data ?? address.body)?.id;
  const order = { items: [{ dishId: dish.id, quantity: 1 }], addressId };

  const before = await call('POST', '/api/user/orders', { token: shopperToken, body: order });
  assert.ok([200, 201].includes(before.status), `expected an order, got ${before.status}`);

  await call('PATCH', `/api/admin/merchants/${merchantId}`, { token, body: { status: 'suspended' } });
  const after = await call('POST', '/api/user/orders', { token: shopperToken, body: order });
  assert.equal(after.status, 403);
  assert.equal(after.body.error.code, 'merchant_suspended');

  await call('PATCH', `/api/admin/merchants/${merchantId}`, { token, body: { status: 'active' } });
});


test('popular dishes rank on real orders first', async () => {
  const response = await call('GET', '/api/user/dishes/popular?pageSize=5');
  assert.equal(response.status, 200);
  assert.equal(response.body.data.length, 5);
  assert.ok(response.body.meta.total > 5);
  const counts = response.body.data.map((row) => row.orderCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok(row.image.startsWith('http'), 'every image is absolute');
    assert.ok(!row.image.includes('localhost'), 'no localhost in a payload');
  }
});

test('an image stored against localhost is served from the public origin', async () => {
  const { store } = require('../src/repositories/store');
  const dish = store.dishes[0];
  const original = dish.image;
  dish.image = 'http://localhost:8080/images/dishes/margherita.jpg';
  const response = await call('GET', `/api/user/dishes/${dish.id}`);
  const payload = response.body.data ?? response.body;
  assert.ok(!payload.image.includes('localhost'), payload.image);
  assert.ok(payload.image.endsWith('/images/dishes/margherita.jpg'), payload.image);
  dish.image = original;
});
