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

  await call('PUT', '/api/user/cart', {
    token: theirs,
    body: { lines: [{ dishId: 'caesar-salad', size: 'Small', quantity: 3 }] },
  });

  const myCart = await call('GET', '/api/user/cart', { token: mine });
  const theirCart = await call('GET', '/api/user/cart', { token: theirs });

  assert.equal(myCart.body.data.lines.length, 3);
  assert.equal(theirCart.body.data.lines.length, 1);
  assert.equal(theirCart.body.data.lines[0].dishId, 'caesar-salad');

  const myOrders = await call('GET', '/api/user/orders', { token: mine });
  const theirOrders = await call('GET', '/api/user/orders', { token: theirs });
  assert.equal(myOrders.body.data.length, 3);
  assert.equal(theirOrders.body.data.length, 0);
});

test('a new account starts empty, not with the demo data', async () => {
  const token = await second();
  const me = await call('GET', '/api/auth/me', { token });
  const addresses = await call('GET', '/api/user/addresses', { token });
  const cards = await call('GET', '/api/user/payment-methods', { token });

  assert.equal(me.body.data.email, 'mona@madar.food');
  assert.deepEqual(addresses.body.data, []);
  assert.deepEqual(cards.body.data, []);
});

test('one account cannot read the other account order by id', async () => {
  const mine = await demo();
  const theirs = await second();

  const myOrders = await call('GET', '/api/user/orders', { token: mine });
  const orderId = myOrders.body.data[0].id;

  const asOwner = await call('GET', `/api/user/orders/${orderId}`, { token: mine });
  assert.equal(asOwner.status, 200);

  const asOther = await call('GET', `/api/user/orders/${orderId}`, { token: theirs });
  assert.equal(asOther.status, 404);
  assert.equal(asOther.body.error.code, 'order_not_found');
});

test('an order placed by one account never lands in the other', async () => {
  const mine = await demo();
  const theirs = await second();

  const placed = await call('POST', '/api/user/orders', {
    token: theirs,
    body: { items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }] },
  });
  assert.equal(placed.status, 201);
  assert.ok(placed.body.data.id);

  const theirOrders = await call('GET', '/api/user/orders', { token: theirs });
  assert.equal(theirOrders.body.data.length, 1);

  const myOrders = await call('GET', '/api/user/orders', { token: mine });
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
  const me = await call('GET', '/api/auth/me', { token });
  assert.equal(me.status, 200);
  assert.equal(me.body.data.email, 'amine@madar.food');
});

test('a new account can add its first address and payment method', async () => {
  const token = await second();

  const created = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 Nile Street', city: 'Sohag' },
  });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.label, 'Home');
  assert.equal(created.body.data.isDefault, true);

  const card = await call('POST', '/api/user/payment-methods', {
    token,
    body: { brand: 'Cash on delivery' },
  });
  assert.equal(card.status, 201);
  assert.equal(card.body.data.last4, '');

  const addresses = await call('GET', '/api/user/addresses', { token });
  const cards = await call('GET', '/api/user/payment-methods', { token });
  assert.equal(addresses.body.data.length, 1);
  assert.equal(cards.body.data.length, 1);
});

test('an address without a city is refused', async () => {
  const token = await second();
  const refused = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 Nile Street' },
  });
  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'validation_failed');
});

test('an address keeps its map point, its details and its notes', async () => {
  const token = await second();

  const created = await call('POST', '/api/user/addresses', {
    token,
    body: {
      label: 'Home',
      line: '12 El Bahr Street',
      city: 'Mansoura',
      details: 'Building 4, 3rd floor, apt 7',
      notes: 'Ring twice',
      lat: 31.0409,
      lng: 31.3785,
    },
  });

  assert.equal(created.status, 201);
  assert.equal(created.body.data.label, 'Home');
  assert.equal(created.body.data.city, 'Mansoura');
  assert.equal(created.body.data.details, 'Building 4, 3rd floor, apt 7');
  assert.equal(created.body.data.notes, 'Ring twice');
  assert.equal(created.body.data.lat, 31.0409);
  assert.equal(created.body.data.lng, 31.3785);
  // The first address an account saves is the one checkout preselects.
  assert.equal(created.body.data.isDefault, true);
});

test('an address missing its street is refused and names the field', async () => {
  const token = await second();

  const refused = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', city: 'Mansoura' },
  });

  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'validation_failed');
  assert.ok(refused.body.error.details.some((row) => row.field === 'line'));
});

test('a map point needs both numbers, and they have to be real', async () => {
  const token = await second();

  const half = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura', lat: 31.04 },
  });
  assert.equal(half.status, 400);
  assert.ok(half.body.error.details.some((row) => row.field === 'lng'));

  const off = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura', lat: 91, lng: 31 },
  });
  assert.equal(off.status, 400);
  assert.ok(off.body.error.details.some((row) => row.field === 'lat'));
});

test('an address can be edited without sending the whole thing', async () => {
  const token = await second();
  const created = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura' },
  });

  const patched = await call('PATCH', `/api/user/addresses/${created.body.data.id}`, {
    token,
    body: { label: 'Work', notes: 'Leave at the door' },
  });

  assert.equal(patched.status, 200);
  assert.equal(patched.body.data.label, 'Work');
  assert.equal(patched.body.data.notes, 'Leave at the door');
  assert.equal(patched.body.data.line, '12 El Bahr Street');
});

test('only one address is the default at a time', async () => {
  const token = await second();
  const home = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura' },
  });
  const work = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Work', line: '8 Makram Ebeid Street', city: 'Cairo' },
  });
  assert.equal(work.body.data.isDefault, false);

  const made = await call('PATCH', `/api/user/addresses/${work.body.data.id}`, {
    token,
    body: { isDefault: true },
  });
  assert.equal(made.body.data.isDefault, true);

  const all = await call('GET', '/api/user/addresses', { token });
  const defaults = all.body.data.filter((row) => row.isDefault);
  assert.equal(defaults.length, 1);
  assert.equal(defaults[0].id, work.body.data.id);
  assert.equal(all.body.data.find((row) => row.id === home.body.data.id).isDefault, false);
});

test('deleting the default address hands the flag to the next one', async () => {
  const token = await second();
  const first = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura' },
  });
  const secondAddress = await call('POST', '/api/user/addresses', {
    token,
    body: { label: 'Work', line: '8 Makram Ebeid Street', city: 'Cairo' },
  });

  const deleted = await call('DELETE', `/api/user/addresses/${first.body.data.id}`, { token });
  assert.equal(deleted.status, 204);

  const all = await call('GET', '/api/user/addresses', { token });
  assert.equal(all.body.data.length, 1);
  assert.equal(all.body.data[0].id, secondAddress.body.data.id);
  assert.equal(all.body.data[0].isDefault, true);
});

test('one account cannot read or change the address of another', async () => {
  const mine = await demo();
  const theirs = await second();

  const myAddresses = await call('GET', '/api/user/addresses', { token: mine });
  const target = myAddresses.body.data[0].id;

  const patch = await call('PATCH', `/api/user/addresses/${target}`, {
    token: theirs,
    body: { label: 'Mine now' },
  });
  const remove = await call('DELETE', `/api/user/addresses/${target}`, { token: theirs });

  assert.equal(patch.status, 404);
  assert.equal(remove.status, 404);
  const after = await call('GET', '/api/user/addresses', { token: mine });
  assert.equal(after.body.data[0].label, 'Home');
});

test('a payment method can be made the default, and only one is', async () => {
  const token = await second();
  await call('POST', '/api/user/payment-methods', { token, body: { brand: 'Cash on delivery' } });
  const card = await call('POST', '/api/user/payment-methods', { token, body: { brand: 'Visa', last4: '4242' } });

  const made = await call('PATCH', `/api/user/payment-methods/${card.body.data.id}`, {
    token,
    body: { isDefault: true },
  });
  assert.equal(made.status, 200);
  assert.equal(made.body.data.isDefault, true);

  const all = await call('GET', '/api/user/payment-methods', { token });
  assert.equal(all.body.data.filter((row) => row.isDefault).length, 1);
  assert.equal(all.body.data.find((row) => row.isDefault).id, card.body.data.id);
});

test('a payment method can be removed, and the default moves on', async () => {
  const token = await second();
  const cash = await call('POST', '/api/user/payment-methods', { token, body: { brand: 'Cash on delivery' } });
  const card = await call('POST', '/api/user/payment-methods', { token, body: { brand: 'Visa', last4: '4242' } });

  const removed = await call('DELETE', `/api/user/payment-methods/${cash.body.data.id}`, { token });
  assert.equal(removed.status, 204);

  const all = await call('GET', '/api/user/payment-methods', { token });
  assert.equal(all.body.data.length, 1);
  assert.equal(all.body.data[0].id, card.body.data.id);
  assert.equal(all.body.data[0].isDefault, true);

  const missing = await call('DELETE', '/api/user/payment-methods/card-99', { token });
  assert.equal(missing.status, 404);
});
