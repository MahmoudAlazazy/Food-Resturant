'use strict';

process.env.JWT_SECRET = 'test-secret';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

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

const demo = async () => {
  const { body } = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  return body.data.token;
};

const second = async () => {
  const { body } = await call('POST', '/api/auth/register', {
    body: { name: 'Mona', email: 'mona@madar.food', phone: '+201000000001', password: 'MonaPass2026' },
  });
  return body.data.token;
};

test('two accounts each see their own cart and orders', async () => {
  const mine = await demo();
  const theirs = await second();

  await call('PUT', '/api/me/cart', {
    token: theirs,
    body: { lines: [{ dishId: 'caesar-salad', size: 'Small', quantity: 3 }] },
  });

  const myCart = await call('GET', '/api/me/cart', { token: mine });
  const theirCart = await call('GET', '/api/me/cart', { token: theirs });

  assert.equal(myCart.body.data.lines.length, 3);
  assert.equal(theirCart.body.data.lines.length, 1);
  assert.equal(theirCart.body.data.lines[0].dishId, 'caesar-salad');

  const myOrders = await call('GET', '/api/me/orders', { token: mine });
  const theirOrders = await call('GET', '/api/me/orders', { token: theirs });
  assert.equal(myOrders.body.data.length, 3);
  assert.equal(theirOrders.body.data.length, 0);
});

test('a new account starts empty, not with the demo data', async () => {
  const token = await second();
  const me = await call('GET', '/api/me', { token });
  const addresses = await call('GET', '/api/me/addresses', { token });
  const cards = await call('GET', '/api/me/payment-methods', { token });

  assert.equal(me.body.data.email, 'mona@madar.food');
  assert.deepEqual(addresses.body.data, []);
  assert.deepEqual(cards.body.data, []);
});

test('one account cannot read the other account order by id', async () => {
  const mine = await demo();
  const theirs = await second();

  const myOrders = await call('GET', '/api/me/orders', { token: mine });
  const orderId = myOrders.body.data[0].id;

  const asOwner = await call('GET', `/api/orders/${orderId}`, { token: mine });
  assert.equal(asOwner.status, 200);

  const asOther = await call('GET', `/api/orders/${orderId}`, { token: theirs });
  assert.equal(asOther.status, 404);
  assert.equal(asOther.body.error.code, 'order_not_found');
});

test('an order placed by one account never lands in the other', async () => {
  const mine = await demo();
  const theirs = await second();

  const placed = await call('POST', '/api/orders', {
    token: theirs,
    body: { items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }] },
  });
  assert.equal(placed.status, 201);
  assert.ok(placed.body.data.id);

  const theirOrders = await call('GET', '/api/me/orders', { token: theirs });
  assert.equal(theirOrders.body.data.length, 1);

  const myOrders = await call('GET', '/api/me/orders', { token: mine });
  assert.equal(myOrders.body.data.length, 3);
  assert.ok(myOrders.body.data.every((order) => order.id !== placed.body.data.id));
});

test('registering an email that is taken answers 409', async () => {
  await second();
  const again = await call('POST', '/api/auth/register', {
    body: { name: 'Mona again', email: 'mona@madar.food', phone: '+201000000002', password: 'Another2026' },
  });
  assert.equal(again.status, 409);
  assert.equal(again.body.error.code, 'email_in_use');
});

test('the seeded demo account still signs in', async () => {
  const token = await demo();
  const me = await call('GET', '/api/me', { token });
  assert.equal(me.status, 200);
  assert.equal(me.body.data.email, 'amine@madar.food');
});

test('a new account can add its first address and payment method', async () => {
  const token = await second();

  const created = await call('POST', '/api/me/addresses', {
    token,
    body: { label: 'Home', line: '12 Nile Street', city: 'Sohag' },
  });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.label, 'Home');
  assert.equal(created.body.data.isDefault, true);

  const card = await call('POST', '/api/me/payment-methods', {
    token,
    body: { brand: 'Cash on delivery' },
  });
  assert.equal(card.status, 201);
  assert.equal(card.body.data.last4, '');

  const addresses = await call('GET', '/api/me/addresses', { token });
  const cards = await call('GET', '/api/me/payment-methods', { token });
  assert.equal(addresses.body.data.length, 1);
  assert.equal(cards.body.data.length, 1);
});

test('an address without a city is refused', async () => {
  const token = await second();
  const refused = await call('POST', '/api/me/addresses', {
    token,
    body: { label: 'Home', line: '12 Nile Street' },
  });
  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'validation_failed');
});
