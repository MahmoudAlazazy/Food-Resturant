'use strict';

process.env.JWT_SECRET = 'test-secret';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const jwt = require('jsonwebtoken');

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
  const { status, body } = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  assert.equal(status, 200);
  return body.data.token;
};

test('sign in returns a signed token, not a fixed string', async () => {
  const token = await signIn();
  assert.notEqual(token, 'demo-token');
  assert.equal(token.split('.').length, 3);
  const payload = jwt.verify(token, 'test-secret');
  assert.equal(typeof payload.sub, 'string');
  assert.ok(payload.exp > payload.iat);
});

test('protected routes answer 401 without a token', async () => {
  const guarded = [
    ['GET', '/api/auth/me'],
    ['PATCH', '/api/auth/me'],
    ['GET', '/api/user/cart'],
    ['PUT', '/api/user/cart'],
    ['GET', '/api/user/orders'],
    ['GET', '/api/user/orders/order-1'],
    ['POST', '/api/user/orders'],
  ];
  for (const [method, path] of guarded) {
    const { status, body } = await call(method, path, { body: method === 'GET' ? undefined : {} });
    assert.equal(status, 401, `${method} ${path} should be protected`);
    assert.equal(body.error.code, 'token_missing');
  }
});

test('a bad or expired token answers 401 with its own code', async () => {
  const bad = await call('GET', '/api/auth/me', { token: 'not-a-token' });
  assert.equal(bad.status, 401);
  assert.equal(bad.body.error.code, 'token_invalid');

  const expired = jwt.sign({ sub: 'user-1' }, 'test-secret', { expiresIn: -10 });
  const stale = await call('GET', '/api/auth/me', { token: expired });
  assert.equal(stale.status, 401);
  assert.equal(stale.body.error.code, 'token_expired');
});

test('the token opens the account and order routes', async () => {
  const token = await signIn();
  const me = await call('GET', '/api/auth/me', { token });
  assert.equal(me.status, 200);
  assert.equal(me.body.data.email, 'amine@madar.food');

  const cart = await call('GET', '/api/user/cart', { token });
  assert.equal(cart.status, 200);

  const orders = await call('GET', '/api/user/orders', { token });
  assert.equal(orders.status, 200);
});

test('wrong credentials never hand out a token', async () => {
  const unknown = await call('POST', '/api/auth/login', {
    body: { email: 'nobody@madar.food', password: 'MadarFood2026!' },
  });
  assert.equal(unknown.status, 401, JSON.stringify(unknown.body).slice(0, 300));
  assert.equal(unknown.body.error.code, 'invalid_credentials');

  const wrongPassword = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'not-the-password' },
  });
  assert.equal(wrongPassword.status, 401);
  assert.equal(wrongPassword.body.error.code, 'invalid_credentials');
});

test('registering sets the password used by the next sign in', async () => {
  const created = await call('POST', '/api/auth/register', {
    body: { name: 'Mona', email: 'mona@madar.food', phone: '+201000000001', password: 'MonaPass2026' },
  });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.user.email, 'mona@madar.food');
  assert.ok(created.body.data.token.split('.').length === 3);

  const withOld = await call('POST', '/api/auth/login', {
    body: { email: 'mona@madar.food', password: 'MadarFood2026!' },
  });
  assert.equal(withOld.status, 401);

  const withNew = await call('POST', '/api/auth/login', {
    body: { email: 'mona@madar.food', password: 'MonaPass2026' },
  });
  assert.equal(withNew.status, 200);
  assert.equal(withNew.body.data.user.name, 'Mona');
});

test('an account made without a phone can sign in, but cannot order until the profile has one', async () => {
  const created = await call('POST', '/api/auth/register', {
    body: { name: 'Nadia', email: 'nadia@madar.food', password: 'NadiaPass2026' },
  });
  assert.equal(created.status, 201, JSON.stringify(created.body).slice(0, 300));
  assert.equal(created.body.data.user.phone, null);
  const token = created.body.data.token;

  const refused = await call('POST', '/api/user/orders', {
    token,
    body: { items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }] },
  });
  assert.equal(refused.status, 400);
  assert.equal(refused.body.error.code, 'phone_required');

  const saved = await call('PATCH', '/api/auth/me', { token, body: { phone: '+201000000009' } });
  assert.equal(saved.status, 200);
  assert.equal(saved.body.data.phone, '+201000000009');

  const placed = await call('POST', '/api/user/orders', {
    token,
    body: { items: [{ dishId: 'margherita', size: 'Small', quantity: 1 }] },
  });
  assert.equal(placed.status, 201, JSON.stringify(placed.body).slice(0, 300));
});

test('reset-password names the field it is missing', async () => {
  const response = await fetch(`${base}/api/auth/reset-password`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email: 'amine@madar.food', code: '123456', password: 'short' }),
  });
  const body = await response.json();
  assert.equal(response.status, 400);
  assert.ok(body.error.details.some((row) => row.field === 'password'));
});
