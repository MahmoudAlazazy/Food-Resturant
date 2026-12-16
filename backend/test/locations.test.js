'use strict';

process.env.ADMIN_API_KEY = 'test-admin-key';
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

const call = async (method, path, { body, headers } = {}) => {
  const response = await fetch(`${base}${path}`, {
    method,
    headers: headers ?? { 'content-type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, body: text ? JSON.parse(text) : null };
};

const KEY = { 'x-admin-key': 'test-admin-key', 'content-type': 'application/json' };

test('the tree carries all 27 governorates with their centers', async () => {
  const { status, body } = await call('GET', '/api/locations');
  assert.equal(status, 200);
  assert.equal(body.data.length, 27);
  const total = body.data.reduce((sum, gov) => sum + gov.centers.length, 0);
  assert.equal(total, 208);
  const dakahlia = body.data.find((gov) => gov.name === 'الدقهلية');
  assert.equal(dakahlia.centers.length, 17);
  assert.ok(dakahlia.centers.some((center) => center.name === 'المنصورة'));
  const giza = body.data.find((gov) => gov.name === 'الجيزة');
  assert.equal(giza.needsReview, true);
});

test('every restaurant sits in a real center inside its governorate', async () => {
  const tree = (await call('GET', '/api/locations')).body.data;
  const byId = new Map(tree.map((gov) => [gov.id, gov]));
  const restaurants = (await call('GET', '/api/restaurants')).body.data;
  assert.ok(restaurants.length > 1);
  for (const restaurant of restaurants) {
    const governorate = byId.get(restaurant.governorateId);
    assert.ok(governorate, `${restaurant.id} has a governorate`);
    assert.ok(
      governorate.centers.some((center) => center.id === restaurant.centerId),
      `${restaurant.id} has a center inside its governorate`,
    );
  }
  const governorates = new Set(restaurants.map((restaurant) => restaurant.governorateId));
  assert.ok(governorates.size > 3, 'restaurants are spread over several governorates');
});

test('filtering by governorate keeps only its restaurants', async () => {
  const all = (await call('GET', '/api/restaurants')).body.data;
  const { status, body } = await call('GET', '/api/restaurants?governorateId=gov-8');
  assert.equal(status, 200);
  assert.ok(body.data.length > 0);
  assert.ok(body.data.every((restaurant) => restaurant.governorateId === 'gov-8'));
  assert.ok(body.data.length < all.length);
});

test('filtering by center narrows it further', async () => {
  const governorate = (await call('GET', '/api/restaurants?governorateId=gov-8')).body.data;
  const centerId = governorate[0].centerId;
  const { body } = await call(
    'GET',
    `/api/restaurants?governorateId=gov-8&centerId=${centerId}`,
  );
  assert.ok(body.data.length >= 1);
  assert.ok(body.data.every((restaurant) => restaurant.centerId === centerId));

  const empty = await call('GET', '/api/restaurants?governorateId=gov-8&centerId=gov-8-c-17');
  assert.equal(empty.status, 200);
  assert.deepEqual(empty.body.data, []);
});

test('a center that is not inside the governorate answers 400', async () => {
  const { status, body } = await call(
    'GET',
    '/api/restaurants?governorateId=gov-8&centerId=gov-1-c-1',
  );
  assert.equal(status, 400);
  assert.equal(body.error.code, 'center_not_in_governorate');
});

test('the home feed and the offers follow the same area', async () => {
  const home = await call('GET', '/api/home?governorateId=gov-23');
  assert.equal(home.status, 200);
  assert.ok(home.body.data.nearbyRestaurants.every((row) => row.governorateId === 'gov-23'));
  assert.ok(home.body.data.nearbyRestaurants.length >= 1);

  const offers = await call('GET', '/api/offers?governorateId=gov-23');
  const all = await call('GET', '/api/offers');
  assert.equal(offers.status, 200);
  assert.ok(offers.body.data.length <= all.body.data.length);
});

test('no filter still returns the whole catalog', async () => {
  const { body } = await call('GET', '/api/restaurants');
  assert.equal(body.data.length, 8);
});

test('admin can add a governorate and a center inside it', async () => {
  const created = await call('POST', '/api/admin/governorates', {
    headers: KEY,
    body: { id: 'gov-test', name: 'محافظة تجريبية' },
  });
  assert.equal(created.status, 201);

  const center = await call('POST', '/api/admin/centers', {
    headers: KEY,
    body: { id: 'gov-test-c-1', governorateId: 'gov-test', name: 'مركز تجريبي' },
  });
  assert.equal(center.status, 201);
  assert.equal(center.body.data.governorateId, 'gov-test');

  const tree = (await call('GET', '/api/locations')).body.data;
  assert.equal(tree.length, 28);
  assert.equal(tree.find((gov) => gov.id === 'gov-test').centers.length, 1);

  const renamed = await call('PATCH', '/api/admin/centers/gov-test-c-1', {
    headers: KEY,
    body: { name: 'مركز جديد' },
  });
  assert.equal(renamed.body.data.name, 'مركز جديد');

  assert.equal((await call('DELETE', '/api/admin/centers/gov-test-c-1', { headers: KEY })).status, 204);
  assert.equal((await call('DELETE', '/api/admin/governorates/gov-test', { headers: KEY })).status, 204);
});

test('a center cannot be added to a governorate that does not exist', async () => {
  const { status, body } = await call('POST', '/api/admin/centers', {
    headers: KEY,
    body: { governorateId: 'gov-999', name: 'مركز' },
  });
  assert.equal(status, 404);
  assert.equal(body.error.code, 'governorate_not_found');
});

test('a governorate or center that restaurants use cannot be deleted', async () => {
  const restaurant = (await call('GET', '/api/restaurants?governorateId=gov-8')).body.data[0];
  const governorate = await call('DELETE', `/api/admin/governorates/${restaurant.governorateId}`, {
    headers: KEY,
  });
  assert.equal(governorate.status, 409);
  assert.equal(governorate.body.error.code, 'governorate_in_use');

  const center = await call('DELETE', `/api/admin/centers/${restaurant.centerId}`, { headers: KEY });
  assert.equal(center.status, 409);
  assert.equal(center.body.error.code, 'center_in_use');
});

test('admin restaurant create needs a real center', async () => {
  const missing = await call('POST', '/api/admin/restaurants', {
    headers: KEY,
    body: { id: 'no-place', name: 'No Place', address: 'Somewhere' },
  });
  assert.equal(missing.status, 400);
  assert.equal(missing.body.error.code, 'location_required');

  const mismatch = await call('POST', '/api/admin/restaurants', {
    headers: KEY,
    body: {
      id: 'wrong-place',
      name: 'Wrong Place',
      address: 'Somewhere',
      governorateId: 'gov-8',
      centerId: 'gov-1-c-1',
    },
  });
  assert.equal(mismatch.status, 400);
  assert.equal(mismatch.body.error.code, 'center_not_in_governorate');
});
