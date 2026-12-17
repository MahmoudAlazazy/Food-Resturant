'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');

let server;
let base;
let TOKEN;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(async () => {
  reset();
  const registered = await fetch(`${base}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ name: 'Mona Kamal', email: 'mona@test.local', password: 'test-password-1' }),
  });
  TOKEN = (await registered.json()).data.token;
});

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

test('a restaurant with no reviews reports zero and an empty list', async () => {
  const res = await call('GET', '/api/user/restaurants/pizza-31/reviews');
  assert.equal(res.status, 200);
  assert.equal(res.body.data.reviewCount, 0);
  assert.equal(res.body.data.rating, null);
  assert.deepEqual(res.body.data.items, []);
});

test('posting a review moves the restaurant rating and count', async () => {
  const created = await call('POST', '/api/user/restaurants/pizza-31/reviews', {
    token: TOKEN,
    body: { rating: 5, comment: 'أحسن بيتزا في المنصورة' },
  });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.rating, 5);
  assert.equal(created.body.data.reviewCount, 1);
  assert.equal(created.body.data.review.userName, 'Mona K.');

  const list = await call('GET', '/api/user/restaurants/pizza-31/reviews');
  assert.equal(list.body.data.items.length, 1);
  assert.equal(list.body.data.items[0].rating, 5);

  // Every catalog read of that restaurant carries the new numbers.
  const detail = await call('GET', '/api/user/restaurants/pizza-31');
  assert.equal(detail.body.data.rating, 5);
  assert.equal(detail.body.data.ratingCount, 1);
  assert.equal(detail.body.data.reviewCount, 1);
  const listAll = await call('GET', '/api/user/restaurants');
  const row = listAll.body.data.find((item) => item.id === 'pizza-31');
  assert.equal(row.rating, 5);
  assert.equal(row.reviewCount, 1);
});

test('a second review from the same customer is refused with 409', async () => {
  await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: TOKEN, body: { rating: 4 } });
  const again = await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: TOKEN, body: { rating: 2 } });
  assert.equal(again.status, 409);
  assert.equal(again.body.error.code, 'already_reviewed');
});

test('a rating outside 1..5 or a comment that is too long is refused', async () => {
  for (const body of [{ rating: 0 }, { rating: 6 }, { rating: 3.5 }, { rating: '4' }, { rating: 4, comment: 'x'.repeat(501) }]) {
    const res = await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: TOKEN, body });
    assert.equal(res.status, 400, JSON.stringify(body));
    assert.equal(res.body.error.code, 'validation_failed');
  }
});

test('posting a review needs a session, and the restaurant has to exist', async () => {
  assert.equal((await call('POST', '/api/user/restaurants/pizza-31/reviews', { body: { rating: 5 } })).status, 401);
  assert.equal((await call('GET', '/api/user/restaurants/no-such/reviews')).status, 404);
  const missing = await call('POST', '/api/user/restaurants/no-such/reviews', { token: TOKEN, body: { rating: 5 } });
  assert.equal(missing.status, 404);
});

test('the average is rounded to one decimal across several customers', async () => {
  const second = await fetch(`${base}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ name: 'Omar Said', email: 'omar@test.local', password: 'test-password-1' }),
  });
  const other = (await second.json()).data.token;

  await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: TOKEN, body: { rating: 5 } });
  const last = await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: other, body: { rating: 4 } });
  assert.equal(last.body.data.reviewCount, 2);
  assert.equal(last.body.data.rating, 4.5);

  const third = await fetch(`${base}/api/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ name: 'Sara Adel', email: 'sara@test.local', password: 'test-password-1' }),
  });
  const sara = (await third.json()).data.token;
  const three = await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: sara, body: { rating: 4 } });
  assert.equal(three.body.data.reviewCount, 3);
  assert.equal(three.body.data.rating, 4.3);
});
