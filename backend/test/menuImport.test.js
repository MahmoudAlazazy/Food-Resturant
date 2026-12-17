'use strict';

process.env.JWT_SECRET = 'test-secret';
process.env.PUBLIC_BASE_URL = 'https://madar-food-api.onrender.com';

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

const signUpMerchant = async (name, email) => {
  const response = await call('POST', '/api/restaurant/auth/register', {
    body: { restaurantName: name, email, password: 'strongpass123' },
  });
  assert.equal(response.status, 201, JSON.stringify(response.body));
  return {
    token: response.body.data.token,
    restaurantId: response.body.data.account.restaurantId,
  };
};

const MENU = {
  categories: [
    {
      name: 'العصائر',
      dishes: [
        {
          name: 'عصير مانجو',
          priceEgp: 45,
          description: 'مانجو طازج',
          sizes: [
            { label: 'وسط', extraEgp: 0 },
            { label: 'كبير', extraEgp: 15 },
          ],
        },
        { name: 'عصير برتقال', priceEgp: 40 },
      ],
    },
    {
      name: 'الحلويات',
      dishes: [{ name: 'بسبوسة', priceEgp: 30 }],
    },
  ],
};

test('a merchant imports a whole menu and the customer app sees it', async () => {
  const merchant = await signUpMerchant('Juice Lab', 'juice-lab@madar.test');
  const imported = await call('POST', '/api/restaurant/menu/import', {
    token: merchant.token,
    body: MENU,
  });
  assert.equal(imported.status, 201, JSON.stringify(imported.body));
  const result = imported.body.data;
  assert.equal(result.restaurantId, merchant.restaurantId);
  assert.equal(result.categoriesCreated, 2);
  assert.equal(result.dishesCreated, 3);

  // the same tables the customer app reads
  const publicDishes = await call('GET', `/api/user/dishes?restaurantId=${merchant.restaurantId}&pageSize=50`);
  assert.equal(publicDishes.status, 200);
  const names = publicDishes.body.data.map((dish) => dish.name);
  assert.deepEqual(names.sort(), ['بسبوسة', 'عصير برتقال', 'عصير مانجو'].sort());

  const mango = publicDishes.body.data.find((dish) => dish.name === 'عصير مانجو');
  assert.equal(mango.priceEgp, 45);
  assert.equal(mango.sizes.length, 2);
  assert.equal(mango.sizes[1].label, 'كبير');
  assert.equal(mango.sizes[1].extraEgp, 15);
  assert.equal(mango.sizes[1].finalPriceEgp, 60, 'the size price is the base plus its extra');
});

test('importing the same menu twice does not duplicate it', async () => {
  const merchant = await signUpMerchant('Twice Kitchen', 'twice@madar.test');
  await call('POST', '/api/restaurant/menu/import', { token: merchant.token, body: MENU });
  const again = await call('POST', '/api/restaurant/menu/import', {
    token: merchant.token,
    body: MENU,
  });
  assert.equal(again.status, 201);
  assert.equal(again.body.data.categoriesCreated, 0);
  assert.equal(again.body.data.dishesCreated, 0);
  assert.equal(again.body.data.dishesSkipped, 3);

  const list = await call('GET', `/api/user/dishes?restaurantId=${merchant.restaurantId}&pageSize=50`);
  assert.equal(list.body.data.length, 3);
});

test('a merchant cannot write into another merchant catalogue', async () => {
  const first = await signUpMerchant('First Kitchen', 'first@madar.test');
  const second = await signUpMerchant('Second Kitchen', 'second@madar.test');

  // the importer writes only into the signed-in merchant's restaurant
  const imported = await call('POST', '/api/restaurant/menu/import', {
    token: second.token,
    body: MENU,
  });
  assert.equal(imported.body.data.restaurantId, second.restaurantId);

  const firstMenu = await call('GET', `/api/user/dishes?restaurantId=${first.restaurantId}&pageSize=50`);
  assert.equal(firstMenu.body.data.length, 0, 'the other merchant got nothing');

  // and the single-dish route refuses a body that names the other restaurant
  const hijack = await call('POST', '/api/restaurant/products', {
    token: second.token,
    body: {
      id: 'hijack-1',
      name: 'مسروق',
      categoryId: 'nope',
      priceEgp: 10,
      restaurantId: first.restaurantId,
    },
  });
  assert.equal(hijack.status, 400);
  assert.equal(hijack.body.error.code, 'restaurant_not_found');
});

test('editing or deleting another merchant dish is a 404', async () => {
  const first = await signUpMerchant('Owner Kitchen', 'owner-kitchen@madar.test');
  const second = await signUpMerchant('Rival Kitchen', 'rival@madar.test');
  const imported = await call('POST', '/api/restaurant/menu/import', {
    token: first.token,
    body: MENU,
  });
  const dishId = imported.body.data.created.dishes[0].id;

  const patch = await call('PATCH', `/api/restaurant/products/${dishId}`, {
    token: second.token,
    body: { priceEgp: 1 },
  });
  assert.equal(patch.status, 404);

  const remove = await call('DELETE', `/api/restaurant/products/${dishId}`, { token: second.token });
  assert.equal(remove.status, 404);

  const stillThere = await call('GET', `/api/user/dishes/${dishId}`);
  assert.equal(stillThere.status, 200);
});

test('an import with a bad row is refused before anything is written', async () => {
  const merchant = await signUpMerchant('Bad Import', 'bad-import@madar.test');
  const bad = await call('POST', '/api/restaurant/menu/import', {
    token: merchant.token,
    body: {
      categories: [
        { name: 'العصائر', dishes: [{ name: 'عصير', priceEgp: 0 }] },
      ],
    },
  });
  assert.equal(bad.status, 400);
  assert.equal(bad.body.error.code, 'validation_failed');
  const list = await call('GET', `/api/user/dishes?restaurantId=${merchant.restaurantId}&pageSize=50`);
  assert.equal(list.body.data.length, 0);
});

test('a merchant cannot import a menu without a token', async () => {
  const response = await call('POST', '/api/restaurant/menu/import', { body: MENU });
  assert.equal(response.status, 401);
});

test('a dish image can be uploaded and used in an import', async () => {
  const merchant = await signUpMerchant('Photo Kitchen', 'photo-kitchen@madar.test');
  // a one-pixel PNG, the smallest honest image
  const png = Buffer.from(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    'base64',
  );
  const form = new FormData();
  form.append('file', new Blob([png], { type: 'image/png' }), 'dish.png');
  const uploaded = await fetch(`${base}/api/restaurant/uploads`, {
    method: 'POST',
    headers: { authorization: `Bearer ${merchant.token}` },
    body: form,
  });
  const uploadBody = await uploaded.json();
  assert.equal(uploaded.status, 201, JSON.stringify(uploadBody));
  const url = uploadBody.data.url;
  assert.ok(url.startsWith('http'), url);

  const imported = await call('POST', '/api/restaurant/menu/import', {
    token: merchant.token,
    body: {
      categories: [
        { name: 'صور', dishes: [{ name: 'طبق بصورة', priceEgp: 50, image: url }] },
      ],
    },
  });
  assert.equal(imported.status, 201);
  const dishes = await call('GET', `/api/user/dishes?restaurantId=${merchant.restaurantId}`);
  assert.equal(dishes.body.data[0].image, url);
});
