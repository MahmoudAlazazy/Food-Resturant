'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const createApp = require('../src/app');
const { reset } = require('../src/repositories/store');

let server;
let base;

let SESSION;
let SECOND;

test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => new Promise((resolve) => server.close(resolve)));

test.beforeEach(async () => {
  reset();
  SESSION = await signUp('Test Kitchen', 'kitchen@test.local');
  SECOND = await signUp('Second Kitchen', 'second@test.local');
});

/** Opens a merchant account and returns its session token. */
async function signUp(restaurantName, email) {
  const registered = await fetch(`${base}/api/restaurant/auth/register`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ restaurantName, email, password: 'test-password-123' }),
  });
  const payload = await registered.json();
  return payload.data.token;
}

const PLAIN = { 'content-type': 'application/json' };
const authed = (token = SESSION) => ({ ...PLAIN, authorization: `Bearer ${token}` });

const call = async (method, path, { body, headers, token } = {}) => {
  const response = await fetch(`${base}${path}`, {
    method,
    headers: headers ?? authed(token),
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, body: text ? JSON.parse(text) : null };
};

// No restaurantId: a signed-in merchant always creates on the restaurant it owns.
const dish = (over = {}) => ({
  id: 'test-dish',
  name: 'Test dish',
  categoryId: 'cat-pizza',
  priceEgp: 500,
  ...over,
});

test('every restaurant route answers 401 without a session token', async () => {
  const routes = [
    ['GET', '/api/restaurant/products'],
    ['POST', '/api/restaurant/products'],
    ['PATCH', '/api/restaurant/products/margherita'],
    ['DELETE', '/api/restaurant/products/margherita'],
    ['GET', '/api/restaurant/categories'],
    ['GET', '/api/restaurant/orders'],
    ['GET', '/api/restaurant/stats'],
    ['GET', '/api/restaurant/profile'],
    ['PATCH', '/api/restaurant/profile'],
    ['POST', '/api/restaurant/uploads'],
  ];
  for (const [method, path] of routes) {
    const res = await call(method, path, { headers: PLAIN });
    assert.equal(res.status, 401, `${method} ${path}`);
    assert.equal(res.body.error.code, 'token_missing', `${method} ${path}`);
  }
});

test('a merchant signs in and reads its own account', async () => {
  const me = await call('GET', '/api/restaurant/auth/me');
  assert.equal(me.status, 200);
  assert.equal(me.body.data.restaurantName, 'Test Kitchen');
  assert.equal(me.body.data.restaurantId, 'restaurant-owner-1');
  assert.equal(me.body.data.passwordHash, undefined);

  const login = await call('POST', '/api/restaurant/auth/login', {
    headers: PLAIN,
    body: { email: 'kitchen@test.local', password: 'test-password-123' },
  });
  assert.equal(login.status, 200);
  assert.ok(login.body.data.token);
});

test('the profile carries the account and the restaurant it runs', async () => {
  const profile = await call('GET', '/api/restaurant/profile');
  assert.equal(profile.status, 200);
  assert.equal(profile.body.data.account.restaurantName, 'Test Kitchen');
  assert.equal(profile.body.data.restaurant.id, 'restaurant-owner-1');
});

test('a merchant edits its own restaurant and the app sees the change', async () => {
  const patched = await call('PATCH', '/api/restaurant/profile', {
    body: { restaurantName: 'Test Kitchen Cairo', deliveryMinutes: 45, isOpen: false },
  });
  assert.equal(patched.status, 200);
  assert.equal(patched.body.data.account.restaurantName, 'Test Kitchen Cairo');
  assert.equal(patched.body.data.restaurant.deliveryMinutes, 45);
  assert.equal(patched.body.data.restaurant.deliveryTimeLabel, '45 min');
  assert.equal(patched.body.data.restaurant.isOpen, false);

  const publicOne = await call('GET', '/api/user/restaurants/restaurant-owner-1', { headers: PLAIN });
  assert.equal(publicOne.body.data.name, 'Test Kitchen Cairo');
});

test('the profile refuses an empty patch and a bad delivery time', async () => {
  assert.equal((await call('PATCH', '/api/restaurant/profile', { body: {} })).status, 400);
  const bad = await call('PATCH', '/api/restaurant/profile', { body: { deliveryMinutes: 900 } });
  assert.equal(bad.status, 400);
  assert.equal(bad.body.error.code, 'validation_failed');
});

test('creating a product keeps the field names the app reads', async () => {
  const res = await call('POST', '/api/restaurant/products', { body: dish() });
  assert.equal(res.status, 201);
  assert.equal(res.body.data.id, 'test-dish');
  assert.equal(res.body.data.restaurantId, 'restaurant-owner-1');
  assert.equal(res.body.data.priceEgp, 500);
  assert.equal(res.body.data.oldPriceEgp, null);
  assert.equal(res.body.data.isAvailable, true);
  assert.equal(typeof res.body.data.sortOrder, 'number');
  assert.match(res.body.data.image, /\/images\/dishes\/test-dish\.jpg$/);

  const publicList = await call('GET', '/api/user/dishes', { headers: PLAIN });
  assert.ok(publicList.body.data.some((item) => item.id === 'test-dish'));
});

test('a created product shows up in the home feed for the app', async () => {
  await call('POST', '/api/restaurant/products', { body: dish() });
  const home = await call('GET', '/api/user/home', { headers: PLAIN });
  assert.ok(home.body.data.popularDishes.some((item) => item.id === 'test-dish'));
});

test('creating a product validates price, name, references and image', async () => {
  const res = await call('POST', '/api/restaurant/products', {
    body: dish({ name: '', priceEgp: -5, restaurantId: 'nope', categoryId: 'nope', image: 'not-a-url' }),
  });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'validation_failed');
  const fields = res.body.error.details.map((detail) => detail.field).sort();
  assert.deepEqual(fields, ['image', 'name', 'priceEgp']);
});

test('a category that does not exist is refused with a clear code', async () => {
  const category = await call('POST', '/api/restaurant/products', { body: dish({ categoryId: 'ghost' }) });
  assert.equal(category.status, 400);
  assert.equal(category.body.error.code, 'category_not_found');
});

test('a merchant cannot create a product on another restaurant', async () => {
  const res = await call('POST', '/api/restaurant/products', {
    body: dish({ restaurantId: 'pizza-31' }),
  });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'restaurant_not_found');
});

test('a product id that already exists is a 409', async () => {
  await call('POST', '/api/restaurant/products', { body: dish() });
  const again = await call('POST', '/api/restaurant/products', { body: dish() });
  assert.equal(again.status, 409);
  assert.equal(again.body.error.code, 'dish_exists');
});

test('patching hides an unavailable product from the app but keeps it for the merchant', async () => {
  const created = await call('POST', '/api/restaurant/products', { body: dish() });
  assert.equal(created.status, 201);
  const patched = await call('PATCH', '/api/restaurant/products/test-dish', {
    body: { priceEgp: 700, isAvailable: false },
  });
  assert.equal(patched.status, 200);
  assert.equal(patched.body.data.priceEgp, 700);
  assert.equal(patched.body.data.name, 'Test dish');

  const publicList = await call('GET', '/api/user/dishes', { headers: PLAIN });
  assert.ok(!publicList.body.data.some((item) => item.id === 'test-dish'));

  const ownList = await call('GET', '/api/restaurant/products?includeHidden=true');
  assert.ok(ownList.body.data.some((item) => item.id === 'test-dish'));
  assert.ok(
    !ownList.body.data.some((item) => item.id === 'margherita'),
    "another restaurant's dish stays out",
  );
});

test('an old price that is not above the price is refused', async () => {
  await call('POST', '/api/restaurant/products', { body: dish({ priceEgp: 500 }) });
  const res = await call('PATCH', '/api/restaurant/products/test-dish', { body: { oldPriceEgp: 100 } });
  assert.equal(res.status, 400);
  assert.equal(res.body.error.code, 'invalid_price_pair');
});

test('deleting a product takes it out of the catalog and its restaurant', async () => {
  const created = await call('POST', '/api/restaurant/products', { body: dish() });
  assert.equal(created.status, 201);
  const restaurantId = created.body.data.restaurantId;
  const removed = await call('DELETE', '/api/restaurant/products/test-dish');
  assert.equal(removed.status, 204);
  const dishAfter = await call('GET', '/api/user/dishes/test-dish', { headers: PLAIN });
  assert.equal(dishAfter.status, 404);
  const restaurant = await call('GET', `/api/user/restaurants/${restaurantId}`, { headers: PLAIN });
  assert.ok(!restaurant.body.data.dishIds.includes('test-dish'));
  assert.equal(
    (await call('DELETE', '/api/restaurant/products/margherita')).status,
    404,
    "another restaurant's dish cannot be deleted",
  );
});

test('a merchant cannot touch the products of another restaurant', async () => {
  await call('POST', '/api/restaurant/products', { body: dish() });
  const other = await call('PATCH', '/api/restaurant/products/test-dish', {
    token: SECOND,
    body: { priceEgp: 1 },
  });
  assert.equal(other.status, 404);
  assert.equal(other.body.error.code, 'dish_not_found');
  assert.equal((await call('DELETE', '/api/restaurant/products/test-dish', { token: SECOND })).status, 404);
});

test('categories are created on the merchant own restaurant and can be edited', async () => {
  const category = await call('POST', '/api/restaurant/categories', {
    body: { id: 'cat-sushi', name: 'Sushi', icon: 'burger' },
  });
  assert.equal(category.status, 201);
  assert.equal(category.body.data.restaurantId, 'restaurant-owner-1');
  const patchedCategory = await call('PATCH', '/api/restaurant/categories/cat-sushi', {
    body: { name: 'Sushi bar' },
  });
  assert.equal(patchedCategory.body.data.name, 'Sushi bar');
  assert.equal((await call('DELETE', '/api/restaurant/categories/cat-sushi')).status, 204);
});

test('a category that still has products is refused with 409', async () => {
  const own = await call('POST', '/api/restaurant/categories', {
    body: { id: 'cat-own', name: 'Own', icon: 'food' },
  });
  assert.equal(own.status, 201, JSON.stringify(own.body));
  await call('POST', '/api/restaurant/products', { body: dish({ categoryId: 'cat-own' }) });
  const category = await call('DELETE', '/api/restaurant/categories/cat-own');
  assert.equal(category.status, 409);
  assert.equal(category.body.error.code, 'category_in_use');
  // Another merchant's category is not even visible, so it is a 404, not a 409.
  assert.equal((await call('DELETE', '/api/restaurant/categories/cat-pizza')).status, 404);
});

test('deleting something that does not exist is a 404', async () => {
  const res = await call('DELETE', '/api/restaurant/products/ghost-dish');
  assert.equal(res.status, 404);
  assert.equal(res.body.error.code, 'dish_not_found');
});

test('category metadata is optional and inactive categories stay out of the app', async () => {
  const input = {
    id: 'test-gallery',
    name: 'Gallery food',
    icon: 'food',
    image: 'https://example.com/food.png',
    description: 'A short description',
    isActive: false,
  };
  assert.equal(
    (await call('POST', '/api/restaurant/categories', { body: { ...input, image: 'http://example.com/food.png' } })).status,
    400,
  );
  const created = await call('POST', '/api/restaurant/categories', { body: input });
  assert.equal(created.status, 201);
  assert.equal(created.body.data.image, input.image);
  assert.equal(created.body.data.description, input.description);
  assert.equal(created.body.data.isActive, false);
  assert.ok(
    !(await call('GET', '/api/user/categories', { headers: PLAIN })).body.data.some((row) => row.id === input.id),
    'a menu section is not a public catalog filter',
  );
  assert.ok(
    !(await call('GET', '/api/restaurant/categories')).body.data.some((row) => row.id === input.id),
  );
  assert.ok(
    (await call('GET', '/api/restaurant/categories?includeHidden=true')).body.data.some(
      (row) => row.id === input.id,
    ),
  );
  const changed = await call('PATCH', '/api/restaurant/categories/test-gallery', {
    body: { isActive: true, description: '', image: null },
  });
  assert.equal(changed.body.data.description, '');
  assert.equal(changed.body.data.image, null);
  const row = (await call('GET', '/api/restaurant/categories')).body.data.find(
    (item) => item.id === input.id,
  );
  assert.equal(row.isActive, true);
});

test('a product photo can be uploaded and served back', async () => {
  const png = Buffer.from(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8AAAwAB/AF/6Q0AAAAASUVORK5CYII=',
    'base64',
  );
  const form = new FormData();
  form.append('file', new Blob([png], { type: 'image/png' }), 'photo.png');
  const uploaded = await fetch(`${base}/api/restaurant/uploads`, {
    method: 'POST',
    headers: { authorization: `Bearer ${SESSION}` },
    body: form,
  });
  assert.equal(uploaded.status, 201);
  const payload = await uploaded.json();
  assert.match(payload.data.url, /\/api\/uploads\/u-[a-z0-9]+-[a-z0-9]+\.png$/);

  const served = await fetch(`${base}${new URL(payload.data.url).pathname}`);
  assert.equal(served.status, 200);
  assert.equal(served.headers.get('content-type'), 'image/png');

  assert.equal((await fetch(`${base}/api/uploads/u-nothing.png`)).status, 404);
});
