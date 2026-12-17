'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const { reset, store } = require('../src/repositories/store');

let server;
let base;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));
test.beforeEach(() => reset());

async function get(path) {
  const response = await fetch(`${base}${path}`);
  return { status: response.status, body: await response.json() };
}

/** Adds 60 restaurants, so the default window is smaller than the list. */
function grow() {
  const extra = Array.from({ length: 60 }, (_, index) => ({
    id: `bulk-${index + 1}`,
    name: `Bulk Kitchen ${index + 1}`,
    address: 'Somewhere',
    city: 'Cairo',
    governorate: 'Cairo',
    governorateId: 'gov-1',
    centerId: 'gov-1-c-1',
    rating: 4.5,
    ratingCount: 3,
    deliveryFeeEgp: 200,
    deliveryMinutes: 30,
    deliveryTimeLabel: '30 min',
    isOpen: true,
    image: '',
    dishIds: [],
  }));
  store.restaurants = [...store.restaurants, ...extra];
}

test('the restaurant list defaults to the first twenty and carries the window', async () => {
  grow();
  const { status, body } = await get('/api/user/restaurants');
  assert.equal(status, 200);
  assert.equal(body.data.length, 20);
  assert.deepEqual(body.meta, { page: 1, pageSize: 20, total: 68, totalPages: 4 });
  assert.ok(body.data[0].reviewCount !== undefined);
});

test('page and pageSize walk the list without repeating or dropping rows', async () => {
  grow();
  const first = await get('/api/user/restaurants?page=1&pageSize=30');
  const second = await get('/api/user/restaurants?page=2&pageSize=30');
  const third = await get('/api/user/restaurants?page=3&pageSize=30');
  assert.equal(first.body.data.length, 30);
  assert.equal(second.body.data.length, 30);
  assert.equal(third.body.data.length, 8);
  assert.equal(third.body.meta.totalPages, 3);
  const ids = [...first.body.data, ...second.body.data, ...third.body.data].map((row) => row.id);
  assert.equal(new Set(ids).size, 68);
});

test('a page past the end is an empty list, not an error', async () => {
  const { status, body } = await get('/api/user/restaurants?page=99');
  assert.equal(status, 200);
  assert.deepEqual(body.data, []);
  assert.equal(body.meta.page, 99);
});

test('page and pageSize are validated', async () => {
  for (const query of ['page=0', 'page=-1', 'page=1.5', 'pageSize=0', 'pageSize=101', 'pageSize=abc']) {
    const { status, body } = await get(`/api/user/restaurants?${query}`);
    assert.equal(status, 400, query);
    assert.equal(body.error.code, 'validation_failed');
  }
});

test('the dish list is paged the same way', async () => {
  const { status, body } = await get('/api/user/dishes?pageSize=5');
  assert.equal(status, 200);
  assert.equal(body.data.length, 5);
  assert.equal(body.meta.pageSize, 5);
  assert.ok(body.meta.total >= 18);
});

test('the home feed never returns the whole catalog', async () => {
  grow();
  const { body } = await get('/api/user/home');
  assert.ok(body.data.nearbyRestaurants.length <= 4);
  assert.ok(body.data.popularDishes.length <= 6);
  const size = JSON.stringify(body).length;
  assert.ok(size < 20000, `home payload stayed small (${size} bytes)`);
});
