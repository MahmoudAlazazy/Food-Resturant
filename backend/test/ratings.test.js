'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');

/**
 * The two numbers a card shows, and the cuisine counts on the categories page.
 *
 * A rating that no review supports, or a cuisine count that does not match what
 * the filter returns, is the kind of number a user can catch. These tests hold
 * the API to the rows it actually stores.
 */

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

/** A signed-in customer, so a review can be posted. */
const customer = async (name, email) => {
  const created = await call('POST', '/api/auth/register', {
    body: { name, email, password: 'test-password-1' },
  });
  assert.equal(created.status, 201, JSON.stringify(created.body));
  return created.body.data.token;
};

/** Every restaurant in the catalogue, page by page. */
const allRestaurants = async () => {
  const rows = [];
  for (let page = 1; page <= 50; page += 1) {
    const res = await call('GET', `/api/user/restaurants?page=${page}&pageSize=100`);
    assert.equal(res.status, 200);
    rows.push(...res.body.data);
    if (page >= res.body.meta.totalPages) break;
  }
  return rows;
};

test('a restaurant nobody has reviewed has a null rating and a zero count', async () => {
  const rows = await allRestaurants();
  assert.ok(rows.length > 0);
  for (const row of rows) {
    assert.equal(row.rating, null, `${row.id} has no reviews, so no rating`);
    assert.equal(row.ratingCount, 0, `${row.id} has no invented rating count`);
    assert.equal(row.reviewCount, 0);
  }

  const detail = await call('GET', '/api/user/restaurants/pizza-31');
  assert.equal(detail.status, 200);
  assert.equal(detail.body.data.rating, null);
  assert.equal(detail.body.data.ratingCount, 0);
  assert.equal(detail.body.data.reviewCount, 0);
});

test('the rating and both counts are the reviews, once there are reviews', async () => {
  const mona = await customer('Mona Kamal', 'mona@test.local');
  const omar = await customer('Omar Said', 'omar@test.local');

  await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: mona, body: { rating: 5 } });
  const second = await call('POST', '/api/user/restaurants/pizza-31/reviews', {
    token: omar,
    body: { rating: 4 },
  });
  assert.equal(second.status, 201);

  const detail = await call('GET', '/api/user/restaurants/pizza-31');
  assert.equal(detail.body.data.rating, 4.5, 'the average of the two reviews');
  assert.equal(detail.body.data.ratingCount, 2, 'ratingCount is the number of reviews');
  assert.equal(detail.body.data.reviewCount, 2, 'reviewCount is the same number');

  const reviews = await call('GET', '/api/user/restaurants/pizza-31/reviews');
  assert.equal(reviews.body.data.rating, detail.body.data.rating, 'the tab and the header agree');
  assert.equal(reviews.body.data.reviewCount, detail.body.data.ratingCount);

  const list = await call('GET', '/api/user/restaurants?pageSize=100');
  const row = list.body.data.find((item) => item.id === 'pizza-31');
  assert.equal(row.rating, 4.5);
  assert.equal(row.ratingCount, 2);

  const home = await call('GET', '/api/user/home');
  const card = home.body.data.nearbyRestaurants.find((item) => item.id === 'pizza-31');
  if (card) {
    assert.equal(card.rating, 4.5);
    assert.equal(card.ratingCount, 2);
  }
});

test('a dish carries no rating of its own, only its kitchen does', async () => {
  const mona = await customer('Mona Kamal', 'mona@test.local');
  await call('POST', '/api/user/restaurants/pizza-31/reviews', { token: mona, body: { rating: 5 } });

  const dishes = await call('GET', '/api/user/dishes?pageSize=100');
  assert.equal(dishes.status, 200);
  assert.ok(dishes.body.data.length > 0);
  for (const dish of dishes.body.data) {
    assert.equal(dish.rating, null, `${dish.id} is not reviewed on its own`);
    assert.equal(dish.ratingCount, 0);
  }

  const kitchen = await call('GET', '/api/user/restaurants/pizza-31');
  assert.equal(kitchen.body.data.rating, 5, 'the kitchen rating comes from its reviews');
  assert.equal(kitchen.body.data.reviewCount, 1);

  const other = await call('GET', '/api/user/restaurants/maison-grill');
  assert.equal(other.body.data.rating, null, 'an unreviewed kitchen has no rating');
  assert.equal(other.body.data.ratingCount, 0);

  const menu = await call('GET', '/api/user/restaurants/pizza-31');
  for (const dish of menu.body.data.menu) {
    assert.equal(dish.rating, null);
    assert.equal(dish.ratingCount, 0);
  }
});

test('every cuisine count equals the number of restaurants that hold it', async () => {
  const all = await allRestaurants();
  const cuisines = await call('GET', '/api/user/restaurants/cuisines');
  assert.equal(cuisines.status, 200);

  let summed = 0;
  for (const row of cuisines.body.data) {
    const truth = all.filter((restaurant) => restaurant.cuisine === row.cuisine).length;
    assert.equal(row.count, truth, `${row.cuisine}: the list says ${row.count}, the rows say ${truth}`);
    summed += row.count;

    const filtered = await call(
      'GET',
      `/api/user/restaurants?cuisine=${encodeURIComponent(row.cuisine)}&pageSize=100`,
    );
    assert.equal(filtered.body.meta.total, truth, `${row.cuisine}: the filter returns exactly that many`);
    assert.ok(
      filtered.body.data.every((restaurant) => restaurant.cuisine === row.cuisine),
      `${row.cuisine}: nothing else comes back`,
    );
  }

  const withCuisine = all.filter((restaurant) => String(restaurant.cuisine ?? '').trim()).length;
  assert.equal(summed, withCuisine, 'the cuisine counts add up to the catalogue');
});
