'use strict';

process.env.JWT_SECRET = 'test-secret';
// The public origin every image url must resolve from.
process.env.PUBLIC_BASE_URL = 'https://madar-food-api.onrender.com';

const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const passwordService = require('../src/services/password.service');
process.env.ADMIN_EMAIL = 'owner@madar.food';
process.env.ADMIN_PASSWORD_HASH = passwordService.hash('owner-test-password');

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
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'owner-test-password' },
  });
  return response.body.data.token;
};

test('the owner signs in and gets a token naming the owner', async () => {
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'owner-test-password' },
  });
  assert.equal(response.status, 200);
  assert.equal(response.body.data.owner.email, 'owner@madar.food');
  assert.ok(response.body.data.token);
});

test('a wrong password is refused with invalid_credentials', async () => {
  const response = await call('POST', '/api/admin/auth/login', {
    body: { email: 'owner@madar.food', password: 'not-the-password' },
  });
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'invalid_credentials');
});

test('a shopper token cannot reach the admin surface', async () => {
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const token = shopper.body?.data?.token;
  assert.ok(token, 'the seeded shopper can sign in');
  const response = await call('GET', '/api/admin/stats', { token });
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'token_invalid');
});

test('stats needs a token', async () => {
  const response = await call('GET', '/api/admin/stats');
  assert.equal(response.status, 401);
  assert.equal(response.body.error.code, 'token_missing');
});

test('stats counts the rows the database holds', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/stats', { token });
  assert.equal(response.status, 200);
  const stats = response.body.data;
  assert.ok(stats.merchants.total > 0);
  assert.equal(stats.merchants.total, stats.merchants.active + stats.merchants.suspended);
  assert.ok(stats.customers.total > 0);
  assert.equal(stats.orders.total, 3, 'the three orders the seed ships with');
  assert.equal(stats.reviews.total, 0, 'a fresh store has no reviews');
  assert.equal(stats.governorates.length, 27, 'all 27 governorates, zero included');
  const counts = stats.governorates.map((row) => row.count);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a), 'sorted by count desc');
  assert.ok(Array.isArray(stats.topMerchants));
  assert.ok(stats.topMerchants.length <= 6);
});

test('the merchant list is paged, filtered and sorted', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/merchants?pageSize=5&sort=reviews', { token });
  assert.equal(response.status, 200);
  assert.equal(response.body.data.length, 5);
  assert.ok(response.body.meta.total > 5);
  const counts = response.body.data.map((row) => row.reviewCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok(row.id && row.name);
    assert.ok(['active', 'suspended'].includes(row.status));
  }
});

test('an impossible page size or sort is a 400', async () => {
  const token = await signIn();
  const tooBig = await call('GET', '/api/admin/merchants?pageSize=500', { token });
  assert.equal(tooBig.status, 400);
  assert.equal(tooBig.body.error.code, 'validation_failed');
  const badSort = await call('GET', '/api/admin/merchants?sort=whatever', { token });
  assert.equal(badSort.status, 400);
});

test('suspending a merchant persists, shows in the public payload and blocks orders', async () => {
  const token = await signIn();
  const list = await call('GET', '/api/admin/merchants?pageSize=1', { token });
  const merchant = list.body.data[0];

  const suspended = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(suspended.status, 200);
  assert.equal(suspended.body.data.status, 'suspended');
  assert.ok(suspended.body.data.suspendedAt);

  // idempotent
  const again = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(again.status, 200);

  const publicRow = await call('GET', `/api/user/restaurants/${merchant.id}`);
  const payload = publicRow.body.data ?? publicRow.body;
  assert.equal(payload.suspended, true, 'the shopper app can grey it out');

  const filtered = await call('GET', '/api/admin/merchants?status=suspended', { token });
  assert.equal(filtered.body.meta.total, 1);

  const restored = await call('PATCH', `/api/admin/merchants/${merchant.id}`, {
    token,
    body: { status: 'active' },
  });
  assert.equal(restored.body.data.status, 'active');
  assert.equal(restored.body.data.suspendedAt, null);
});

test('suspending an unknown merchant is a 404', async () => {
  const token = await signIn();
  const response = await call('PATCH', '/api/admin/merchants/nope', {
    token,
    body: { status: 'suspended' },
  });
  assert.equal(response.status, 404);
  assert.equal(response.body.error.code, 'merchant_not_found');
});

test('the customer list carries the order count and joined date', async () => {
  const token = await signIn();
  const response = await call('GET', '/api/admin/customers?pageSize=5&sort=orders', { token });
  assert.equal(response.status, 200);
  assert.ok(response.body.data.length >= 1 && response.body.data.length <= 5);
  assert.ok(response.body.meta.total >= 1);
  const counts = response.body.data.map((row) => row.ordersCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok('joinedAt' in row);
    assert.ok('email' in row);
  }
});

test('search folds Arabic letters and ignores phone spacing', async () => {
  const text = require('../src/domain/text');
  assert.equal(text.normalize('مشويات'), text.normalize('مشويّات'));
  assert.equal(text.normalize('أحمد'), text.normalize('احمد'));
  assert.equal(text.normalize('قهوة'), text.normalize('قهوه'));
  assert.ok(text.matches('010 1234', ['01012345678']));
  assert.ok(text.matches('مشويات', ['مشويات الأمانة']));
  assert.equal(text.matches('بيتزا', ['مشويات الأمانة']), false);
});

test('an order against a suspended merchant is refused with 403', async () => {
  const token = await signIn();
  const list = await call('GET', '/api/admin/merchants?pageSize=1&sort=reviews', { token });
  const merchantId = list.body.data[0].id;
  const menu = await call('GET', `/api/user/dishes?restaurantId=${merchantId}&pageSize=1`);
  const dish = menu.body.data[0];

  // a shopper with a phone can order while the merchant is open
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const shopperToken = shopper.body.data.token;
  await call('PATCH', '/api/auth/me', { token: shopperToken, body: { phone: '01012345678' } });
  const address = await call('POST', '/api/user/addresses', {
    token: shopperToken,
    body: { label: 'home', line1: '1 Nile Street', city: 'Cairo', phone: '01012345678' },
  });
  const addressId = (address.body.data ?? address.body)?.id;
  const order = { items: [{ dishId: dish.id, quantity: 1 }], addressId };

  const before = await call('POST', '/api/user/orders', { token: shopperToken, body: order });
  assert.ok([200, 201].includes(before.status), `expected an order, got ${before.status}`);

  await call('PATCH', `/api/admin/merchants/${merchantId}`, { token, body: { status: 'suspended' } });
  const after = await call('POST', '/api/user/orders', { token: shopperToken, body: order });
  assert.equal(after.status, 403);
  assert.equal(after.body.error.code, 'merchant_suspended');

  await call('PATCH', `/api/admin/merchants/${merchantId}`, { token, body: { status: 'active' } });
});


test('popular dishes rank on real orders first', async () => {
  const response = await call('GET', '/api/user/dishes/popular?pageSize=5');
  assert.equal(response.status, 200);
  assert.equal(response.body.data.length, 5);
  assert.ok(response.body.meta.total > 5);
  const counts = response.body.data.map((row) => row.orderCount);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a));
  for (const row of response.body.data) {
    assert.ok(row.image.startsWith('http'), 'every image is absolute');
    assert.ok(!row.image.includes('localhost'), 'no localhost in a payload');
  }
});

test('an image stored against localhost is served from the public origin', async () => {
  const { store } = require('../src/repositories/store');
  const dish = store.dishes[0];
  const original = dish.image;
  dish.image = 'http://localhost:8080/images/dishes/margherita.jpg';
  const response = await call('GET', `/api/user/dishes/${dish.id}`);
  const payload = response.body.data ?? response.body;
  assert.ok(!payload.image.includes('localhost'), payload.image);
  assert.ok(payload.image.endsWith('/images/dishes/margherita.jpg'), payload.image);
  dish.image = original;
});


test('the owner sends a message and the recipient sees it in the bell', async () => {
  const token = await signIn();
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const shopperToken = shopper.body.data.token;
  const me = await call('GET', '/api/auth/me', { token: shopperToken });
  const userId = (me.body.data ?? me.body).id;

  const sent = await call('POST', '/api/admin/messages', {
    token,
    body: {
      recipientType: 'user',
      recipientId: userId,
      title: 'طلبك في الطريق',
      body: 'السائق على بعد ٥ دقائق\nشكراً لطلبك',
    },
  });
  assert.equal(sent.status, 201);
  assert.equal(sent.body.data.title, 'طلبك في الطريق');
  assert.ok(sent.body.data.body.includes('\n'), 'line breaks survive');

  const list = await call('GET', '/api/user/notifications', { token: shopperToken });
  assert.equal(list.status, 200);
  assert.equal(list.body.meta.unreadCount, 1);
  assert.equal(list.body.data[0].title, 'طلبك في الطريق');

  const read = await call('POST', `/api/user/notifications/${list.body.data[0].id}/read`, {
    token: shopperToken,
  });
  assert.equal(read.status, 200);
  assert.ok(read.body.data.readAt);
  const after = await call('GET', '/api/user/notifications', { token: shopperToken });
  assert.equal(after.body.meta.unreadCount, 0);

  // a different session reads its own (empty) bell, never this customer's
  const stranger = await call('POST', '/api/auth/register', {
    body: { name: 'Stranger', email: 'stranger-notify@madar.test', password: 'StrangerPass1' },
  });
  const strangerToken = stranger.body.data.token;
  const other = await call('GET', '/api/user/notifications', { token: strangerToken });
  assert.equal(other.body.data.length, 0);
  assert.equal(other.body.meta.unreadCount, 0);
});

test('a message to a recipient that does not exist is a 404', async () => {
  const token = await signIn();
  const response = await call('POST', '/api/admin/messages', {
    token,
    body: { recipientType: 'user', recipientId: 'user-does-not-exist', title: 'x', body: 'y' },
  });
  assert.equal(response.status, 404);
  assert.equal(response.body.error.code, 'recipient_not_found');
});

test('a merchant sees the message addressed to its restaurant', async () => {
  const token = await signIn();
  const merchantSignIn = await call('POST', '/api/restaurant/auth/register', {
    body: {
      restaurantName: 'Notify Test Kitchen',
      email: 'notify-kitchen@madar.test',
      password: 'strongpass123',
    },
  });
  assert.equal(merchantSignIn.status, 201, JSON.stringify(merchantSignIn.body));
  const merchantToken = merchantSignIn.body.data.token;
  const account = merchantSignIn.body.data.account ?? merchantSignIn.body.data.restaurant;
  const restaurantId = account.restaurantId ?? account.id;

  const sent = await call('POST', '/api/admin/messages', {
    token,
    body: { recipientType: 'merchant', recipientId: restaurantId, title: 'تنبيه', body: 'راجع قائمتك' },
  });
  assert.equal(sent.status, 201);

  const list = await call('GET', '/api/restaurant/notifications', { token: merchantToken });
  assert.equal(list.status, 200);
  assert.equal(list.body.meta.unreadCount, 1);
  assert.equal(list.body.data[0].title, 'تنبيه');

  const all = await call('POST', '/api/restaurant/notifications/read-all', { token: merchantToken });
  assert.equal(all.body.data.marked, 1);
  const after = await call('GET', '/api/restaurant/notifications', { token: merchantToken });
  assert.equal(after.body.meta.unreadCount, 0);
});

test('a push subscription registers, is stored once per endpoint and can be removed', async () => {
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const shopperToken = shopper.body.data.token;
  const subscription = {
    endpoint: 'https://push.example.com/abc123',
    keys: { p256dh: 'p256dh-value', auth: 'auth-value' },
    userAgent: 'test',
  };
  const first = await call('POST', '/api/user/push/subscriptions', {
    token: shopperToken,
    body: subscription,
  });
  assert.equal(first.status, 201);
  const second = await call('POST', '/api/user/push/subscriptions', {
    token: shopperToken,
    body: subscription,
  });
  assert.equal(second.status, 201);
  const { store } = require('../src/repositories/store');
  assert.equal(
    store.pushSubscriptions.filter((row) => row.endpoint === subscription.endpoint).length,
    1,
    'the same device is one row',
  );
  const removed = await call(
    'DELETE',
    `/api/user/push/subscriptions?endpoint=${encodeURIComponent(subscription.endpoint)}`,
    { token: shopperToken },
  );
  assert.equal(removed.status, 200);
  assert.equal(removed.body.data.removed, true);
});

test('a subscription without keys is refused', async () => {
  const shopper = await call('POST', '/api/auth/login', {
    body: { email: 'amine@madar.food', password: 'MadarFood2026!' },
  });
  const response = await call('POST', '/api/user/push/subscriptions', {
    token: shopper.body.data.token,
    body: { endpoint: 'https://push.example.com/nokeys' },
  });
  assert.equal(response.status, 400);
});


test('the cuisine list is derived from the merchant rows and matches the filter', async () => {
  const list = await call('GET', '/api/user/restaurants/cuisines');
  assert.equal(list.status, 200);
  assert.ok(list.body.data.length > 0, 'at least one cuisine');
  const first = list.body.data[0];
  assert.ok(first.cuisine && first.count > 0);
  const counts = list.body.data.map((row) => row.count);
  assert.deepEqual(counts, [...counts].sort((a, b) => b - a), 'sorted by count');

  const filtered = await call(
    'GET',
    `/api/user/restaurants?cuisine=${encodeURIComponent(first.cuisine)}&pageSize=100`,
  );
  assert.equal(filtered.status, 200);
  assert.equal(filtered.body.meta.total, first.count, 'the count and the filter agree');
  for (const row of filtered.body.data) {
    assert.equal(row.cuisine, first.cuisine, 'only that cuisine comes back');
  }
});

test('a cuisine that does not exist returns an empty page, not everything', async () => {
  const response = await call('GET', '/api/user/restaurants?cuisine=NotARealCuisine');
  assert.equal(response.status, 200);
  assert.equal(response.body.meta.total, 0);
  assert.deepEqual(response.body.data, []);
});


test('the four platform pages are readable without signing in', async () => {
  for (const slug of ['privacy-policy', 'terms', 'about', 'refund-policy']) {
    const response = await call('GET', `/api/user/pages/${slug}`);
    assert.equal(response.status, 200, slug);
    const page = response.body.data;
    assert.equal(page.slug, slug);
    assert.ok(page.title.length > 0);
    assert.ok(page.body.length > 20, 'a page is never blank');
    assert.ok(page.updatedAt);
  }
  const missing = await call('GET', '/api/user/pages/does-not-exist');
  assert.equal(missing.status, 404);
  assert.equal(missing.body.error.code, 'page_not_found');
});

test('the owner rewrites a page and Arabic survives byte for byte', async () => {
  const token = await signIn();
  const original = await call('GET', '/api/admin/pages/terms', { token });
  const body = 'سطر أول\nسطر ثانٍ بعلامات: «اختبار» — وشرطة\n\nسطر رابع';
  const saved = await call('PUT', '/api/admin/pages/terms', {
    token,
    body: { title: 'شروط جديدة', body },
  });
  assert.equal(saved.status, 200);
  assert.equal(saved.body.data.title, 'شروط جديدة');
  assert.equal(saved.body.data.body, body, 'the text is stored exactly as sent');
  assert.equal(saved.body.data.updatedBy, 'owner');

  const published = await call('GET', '/api/user/pages/terms');
  assert.equal(published.body.data.body, body);
  assert.equal(published.body.data.title, 'شروط جديدة');
});

test('unpublishing a page hides it from the app but not from the owner', async () => {
  const token = await signIn();
  const hidden = await call('PUT', '/api/admin/pages/about', { token, body: { published: false } });
  assert.equal(hidden.status, 200);
  assert.equal(hidden.body.data.published, false);

  const publicRead = await call('GET', '/api/user/pages/about');
  assert.equal(publicRead.status, 404);

  const adminRead = await call('GET', '/api/admin/pages/about', { token });
  assert.equal(adminRead.status, 200);
  assert.equal(adminRead.body.data.published, false);

  await call('PUT', '/api/admin/pages/about', { token, body: { published: true } });
  const back = await call('GET', '/api/user/pages/about');
  assert.equal(back.status, 200);
});

test('the page editor refuses an empty body and needs the owner token', async () => {
  const token = await signIn();
  const empty = await call('PUT', '/api/admin/pages/terms', { token, body: {} });
  assert.equal(empty.status, 400);
  assert.equal(empty.body.error.code, 'validation_failed');
  const anonymous = await call('PUT', '/api/admin/pages/terms', { body: { title: 'x' } });
  assert.equal(anonymous.status, 401);
  const list = await call('GET', '/api/admin/pages', { token });
  assert.equal(list.body.data.length, 4);
});
