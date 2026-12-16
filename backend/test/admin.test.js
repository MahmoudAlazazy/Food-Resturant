'use strict';

process.env.ADMIN_API_KEY = 'test-admin-key';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const adminAuth = require('../src/middleware/adminAuth');
const { reset } = require('../src/repositories/store');

let server;
let base;

let SESSION;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
  await signIn();
});

async function signIn() {
  const registered = await fetch(`${base}/api/restaurant/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      restaurantName: 'Test Kitchen',
      email: 'kitchen@test.local',
      password: 'test-password-123',
    }),
  });
  const payload = await registered.json();
  SESSION = payload.data.token;
}

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(async () => {
  reset();
  await signIn();
});

const KEY = { 'x-admin-key': 'test-admin-key', 'content-type': 'application/json' };

/** Catalog writes need the restaurant session; the key still guards the rest. */
const authed = () => ({
  ...KEY,
  authorization: `Bearer ${SESSION}`,
});
const PLAIN = { 'content-type': 'application/json' };

const call = async (method, path, { body, headers } = {}) => {
  const response = await fetch(`${base}${path}`, {
    method,
    headers: headers ?? authed(),
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, body: text ? JSON.parse(text) : null };
};

// No restaurantId: a signed-in account always creates on the restaurant it owns.
const dish = (over = {}) => ({
  id: 'test-dish',
  name: 'Test dish',
  categoryId: 'cat-pizza',
  priceEgp: 500,
  ...over,
});

test('the admin guard refuses a missing key with 401', () => {
  let caught;
  adminAuth({ get: () => undefined }, {}, (error) => {
    caught = error;
  });
  assert.equal(caught.status, 401);
  assert.equal(caught.code, 'admin_key_invalid');
});

test('the admin guard refuses a wrong key with 401', () => {
  let caught;
  adminAuth({ get: () => 'nope' }, {}, (error) => {
    caught = error;
  });
  assert.equal(caught.status, 401);
  assert.equal(caught.code, 'admin_key_invalid');
});

test('the admin guard lets the configured key through', () => {
  let called = false;
  adminAuth({ get: () => 'test-admin-key' }, {}, () => {
    called = true;
  });
  assert.equal(called, true);
});

test('every admin route answers 401 without the header', async () => {
  const routes = [
    ['GET', '/api/admin/dishes'],
    ['POST', '/api/admin/dishes'],
    ['PATCH', '/api/admin/dishes/margherita'],
    ['DELETE', '/api/admin/dishes/margherita'],
    ['GET', '/api/admin/categories'],
    ['GET', '/api/admin/restaurants'],
    ['GET', '/api/admin/offers'],
  ];
  for (const [method, path] of routes) {
    const res = await call(method, path, { headers: PLAIN });
    assert.equal(res.status, 401, `${method} ${path}`);
    // Catalog writes now want a restaurant session; the rest still want the key.
    assert.ok(
      ['admin_key_invalid', 'token_missing'].includes(res.body.error.code),
      `${method} ${path} -> ${res.body.error.code}`,
    );
  }
});

test('creating a dish keeps the field names the app reads', async () => {
  const res = await call('POST', '/api/admin/dishes', { body: dish() });
  assert.equal(res.status, 201);
  assert.equal(res.body.data.id, 'test-dish');
  assert.equal(res.body.data.priceEgp, 500);
  assert.equal(res.body.data.oldPriceEgp, null);
  assert.equal(res.body.data.isAvailable, true);
  assert.equal(typeof res.body.data.sortOrder, 'number');
  assert.match(res.body.data.image, /\/images\/dishes\/test-dish\.jpg$/);

  const publicList = await call('GET', '/api/dishes', { headers: PLAIN });
  assert.ok(publicList.body.data.some((item) => item.id === 'test-dish'));
});

test('a created dish shows up in the home feed for the app', async () => {
  await call('POST', '/api/admin/dishes', { body: dish() });
  const home = await call('GET', '/api/home', { headers: PLAIN });
  assert.ok(home.body.data.popularDishes.some((item) => item.id === 'test-dish'));
});

test('creating a dish validates price, name, references and image', async () => {
  const res = await call('POST', '/api/admin/dishes', {
    body: dish({
      name: '',
      priceEgp: -5,
      restaurantId: 'nope',
      categoryId: 'nope',
      image: 'not-a-url',
    }),
  });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'validation_failed');
  const fields = res.body.error.details.map((detail) => detail.field).sort();
  assert.deepEqual(fields, ['image', 'name', 'priceEgp']);
});

test('a restaurant or category that does not exist is refused with a clear code', async () => {
  const restaurant = await call('POST', '/api/admin/dishes', { body: dish({ restaurantId: 'ghost' }) });
  assert.equal(restaurant.status, 400);
  assert.equal(restaurant.body.error.code, 'restaurant_not_found');
  const category = await call('POST', '/api/admin/dishes', { body: dish({ categoryId: 'ghost' }) });
  assert.equal(category.status, 400);
  assert.equal(category.body.error.code, 'category_not_found');
});

test('a dish id that already exists is a 409', async () => {
  await call('POST', '/api/admin/dishes', { body: dish() });
  const again = await call('POST', '/api/admin/dishes', { body: dish() });
  assert.equal(again.status, 409);
  assert.equal(again.body.error.code, 'dish_exists');
});

test('patching hides an unavailable dish from the app but keeps it for the admin', async () => {
  const created = await call('POST', '/api/admin/dishes', { body: dish() });
  assert.equal(created.status, 201);
  const patched = await call('PATCH', '/api/admin/dishes/test-dish', {
    body: { priceEgp: 700, isAvailable: false },
  });
  assert.equal(patched.status, 200);
  assert.equal(patched.body.data.priceEgp, 700);
  assert.equal(patched.body.data.name, 'Test dish');

  const publicList = await call('GET', '/api/dishes', { headers: PLAIN });
  assert.ok(!publicList.body.data.some((item) => item.id === 'test-dish'));

  const adminList = await call('GET', '/api/admin/dishes?includeHidden=true');
  assert.ok(adminList.body.data.some((item) => item.id === 'test-dish'));
  assert.ok(!adminList.body.data.some((item) => item.id === 'margherita'), 'another restaurant\'s dish stays out');
});

test('an old price that is not above the price is refused', async () => {
  await call('POST', '/api/admin/dishes', { body: dish({ priceEgp: 500 }) });
  const res = await call('PATCH', '/api/admin/dishes/test-dish', { body: { oldPriceEgp: 100 } });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'invalid_price_pair');
});

test('deleting a dish takes it out of the catalog and its restaurant', async () => {
  const created = await call('POST', '/api/admin/dishes', { body: dish() });
  assert.equal(created.status, 201);
  const restaurantId = created.body.data.restaurantId;
  const removed = await call('DELETE', '/api/admin/dishes/test-dish');
  assert.equal(removed.status, 204);
  const dishAfter = await call('GET', '/api/dishes/test-dish', { headers: PLAIN });
  assert.equal(dishAfter.status, 404);
  const restaurant = await call('GET', `/api/restaurants/${restaurantId}`, { headers: PLAIN });
  assert.ok(!restaurant.body.data.dishIds.includes('test-dish'));
  assert.equal((await call('DELETE', '/api/admin/dishes/margherita')).status, 404, 'another restaurant\'s dish cannot be deleted');
});

test('categories, restaurants and offers can be created, patched and deleted', async () => {
  const category = await call('POST', '/api/admin/categories', {
    body: { id: 'cat-sushi', name: 'Sushi', icon: 'burger' },
  });
  assert.equal(category.status, 201);
  const patchedCategory = await call('PATCH', '/api/admin/categories/cat-sushi', {
    body: { name: 'Sushi bar' },
  });
  assert.equal(patchedCategory.body.data.name, 'Sushi bar');
  assert.equal((await call('DELETE', '/api/admin/categories/cat-sushi')).status, 204);

  const restaurant = await call('POST', '/api/admin/restaurants', {
    body: {
      id: 'test-kitchen',
      name: 'Test Kitchen',
      address: 'Kouba, Cairo',
      governorateId: 'gov-1',
      centerId: 'gov-1-c-1',
      deliveryMinutes: 25,
    },
  });
  assert.equal(restaurant.status, 201);
  assert.equal(restaurant.body.data.deliveryTimeLabel, '25 min');
  assert.deepEqual(restaurant.body.data.dishIds, []);
  const patchedRestaurant = await call('PATCH', '/api/admin/restaurants/test-kitchen', {
    body: { deliveryMinutes: 40 },
  });
  assert.equal(patchedRestaurant.body.data.deliveryTimeLabel, '40 min');
  assert.equal((await call('DELETE', '/api/admin/restaurants/test-kitchen')).status, 204);

  const offer = await call('POST', '/api/admin/offers', {
    body: {
      id: 'offer-test',
      title: 'Test offer',
      subtitle: 'On everything',
      dishId: 'margherita',
      discountPercent: 10,
    },
  });
  assert.equal(offer.status, 201);
  const patchedOffer = await call('PATCH', '/api/admin/offers/offer-test', {
    body: { discountPercent: 20 },
  });
  assert.equal(patchedOffer.body.data.discountPercent, 20);
  assert.equal((await call('DELETE', '/api/admin/offers/offer-test')).status, 204);
});

test('a category or restaurant that still has dishes is refused with 409', async () => {
  // The account's own category, holding its own dish: deleting it is a 409.
  const own = await call('POST', '/api/admin/categories', { body: { id: 'cat-own', name: 'Own', icon: 'food' } });
  assert.equal(own.status, 201, JSON.stringify(own.body));
  await call('POST', '/api/admin/dishes', { body: dish({ categoryId: 'cat-own' }) });
  const category = await call('DELETE', '/api/admin/categories/cat-own');
  assert.equal(category.status, 409);
  assert.equal(category.body.error.code, 'category_in_use');
  // Another merchant's category is not even visible, so it is a 404, not a 409.
  const foreign = await call('DELETE', '/api/admin/categories/cat-pizza');
  assert.equal(foreign.status, 404);
  const restaurant = await call('DELETE', '/api/admin/restaurants/pizza-31');
  assert.equal(restaurant.status, 409);
  assert.equal(restaurant.body.error.code, 'restaurant_in_use');
});

test('an offer that points at a missing dish is refused', async () => {
  const res = await call('POST', '/api/admin/offers', {
    body: { id: 'offer-ghost', title: 'Ghost', subtitle: 'Nope', dishId: 'ghost-dish' },
  });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'dish_not_found');
});

test('deleting something that does not exist is a 404', async () => {
  const res = await call('DELETE', '/api/admin/dishes/ghost-dish');
  assert.equal(res.status, 404);
  assert.equal(res.body.error.code, 'dish_not_found');
});

test('category metadata is optional, editable, and inactive categories stay admin-only', async () => {
  const input = { id: 'test-gallery', name: 'Gallery food', icon: 'food', image: 'https://example.com/food.png', description: 'A short description', isActive: false };
  assert.equal((await call('POST', '/api/admin/categories', { body: { ...input, image: 'http://example.com/food.png' } })).status, 400);
  const created = await call('POST', '/api/admin/categories', { body: input });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.image, input.image);
  assert.equal(created.body.data.description, input.description);
  assert.equal(created.body.data.isActive, false);
  assert.ok(!(await call('GET', '/api/categories', { headers: PLAIN })).body.data.some((row) => row.id === input.id));
  assert.ok(!(await call('GET', '/api/admin/categories')).body.data.some((row) => row.id === input.id));
  assert.ok((await call('GET', '/api/admin/categories?includeHidden=true')).body.data.some((row) => row.id === input.id));
  const changed = await call('PATCH', `/api/admin/categories/${input.id}`, { body: { isActive: true, description: '', image: null } });
  assert.equal(changed.body.data.description, '');
  assert.equal(changed.body.data.image, null);
  const row = (await call('GET', '/api/categories', { headers: PLAIN })).body.data.find((row) => row.id === input.id);
  assert.equal(row.isActive, true);
});
