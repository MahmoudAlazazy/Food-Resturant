'use strict';

process.env.ADMIN_API_KEY = 'fixture-admin-orders';
const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const createApp = require('../src/app');
const orders = require('../src/services/orders.service');
const { store, reset, emptyAccount } = require('../src/repositories/store');

let server, base;
const key = { 'X-Admin-Key': 'fixture-admin-orders' };
test.before(async () => {
  server = http.createServer(createApp());
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});
test.after(() => new Promise((resolve) => server.close(resolve)));
test.beforeEach(reset);

async function get(path, headers = key) {
  const response = await fetch(`${base}${path}`, { headers });
  return { status: response.status, headers: response.headers, body: await response.json() };
}

const makeOrder = (account, dishId = 'margherita', quantity = 1) => orders.place(account, { items: [{ dishId, quantity }] });
const safe = (obj) => { for (const field of ['userId', 'address', 'addressId', 'paymentMethod', 'paymentMethodId', 'email', 'phone']) assert.equal(obj[field], undefined, field); };

test('admin order list, detail and stats reject missing or invalid credentials', async () => {
  for (const path of ['/api/admin/orders', '/api/admin/orders/order-1832', '/api/admin/stats']) {
    for (const header of [{}, { 'X-Admin-Key': 'wrong' }, { Authorization: 'Bearer not-the-admin-key' }]) {
      assert.equal((await get(path, header)).status, 401);
    }
  }
});

test('orders filter, paginate, sort newest first and expose the customer the dashboard shows', async () => {
  const placed = makeOrder('user-1');
  const list = await get('/api/admin/orders?page=1&pageSize=1');
  assert.equal(list.status, 200);
  assert.equal(list.headers.get('cache-control'), 'no-store');
  assert.equal(list.body.data.total, 4);
  assert.equal(list.body.data.totalPages, 4);
  assert.equal(list.body.data.items.length, 1);
  assert.equal(list.body.data.items[0].orderNumber, placed.id);
  assert.equal(list.body.data.items[0].customerName, 'Amine');
  assert.equal(list.body.data.items[0].customerPhone, '+213 550 12 34 56');
  assert.match(list.body.data.items[0].deliveryAddress, /Home/);
  assert.match(list.body.data.items[0].paymentMethodLabel, /Visa/);
  safe(list.body.data.items[0]);
  const delivered = (await get('/api/admin/orders?status=delivered&page=2&pageSize=2')).body.data;
  assert.equal(delivered.total, 3);
  assert.equal(delivered.items.length, 1);
  assert.equal(delivered.items[0].orderNumber, 'order-1802');
  const oneRestaurant = (await get('/api/admin/orders?restaurantId=pizza-31&status=preparing')).body.data;
  assert.equal(oneRestaurant.total, 1);
  assert.equal((await get('/api/admin/orders?page=100')).body.data.items.length, 0);
});

test('query validation rejects duplicates, invalid status and out-of-range pagination', async () => {
  for (const query of ['page=0', 'page=1&page=2', 'page=1.5', 'pageSize=101', 'status=active', 'restaurantId=bad%20id']) {
    const result = await get(`/api/admin/orders?${query}`);
    assert.equal(result.status, 400, query);
    assert.equal(result.body.error.code, 'validation_failed');
  }
});

test('details return the exact order when account-local numbers collide', async () => {
  const first = store.accounts['user-1'].orders[0];
  store.accounts['fixture-user'] = emptyAccount({ id: 'fixture-user' });
  store.accounts['fixture-user'].orders = [{ ...first, userId: 'fixture-user', items: [{ dishId: 'grilled-chicken', name: 'Grilled Chicken', size: 'Regular', quantity: 2, unitPriceEgp: 1350 }] }];
  const list = (await get('/api/admin/orders')).body.data.items.filter((row) => row.orderNumber === first.id);
  assert.equal(list.length, 2);
  assert.notEqual(list[0].id, list[1].id);
  assert.equal((await get(`/api/admin/orders/${first.id}`)).status, 409);
  const details = await Promise.all(list.map(({ id }) => get(`/api/admin/orders/${id}`)));
  for (const result of details) { assert.equal(result.status, 200); safe(result.body.data); }
  assert.deepEqual(details.map((result) => result.body.data.items[0].name).sort(), ['Grilled Chicken', 'Margherita']);
  assert.equal((await get('/api/admin/orders/order-no-such-id')).status, 404);
});

test('stats report only delivered food sales and top-item quantities', async () => {
  const preparing = makeOrder('user-1', 'margherita', 3);
  const before = (await get('/api/admin/stats')).body.data;
  assert.deepEqual(before.counts, { preparing: 1, on_the_way: 0, delivered: 3 });
  assert.equal(before.orderCount, 4);
  assert.equal(before.revenueEgp, 2810);
  orders.setStatus(preparing.id, 'delivered');
  const after = (await get('/api/admin/stats')).body.data;
  assert.equal(after.revenueEgp, 4730);
  assert.deepEqual(after.topDishes[0], { dishId: 'margherita', name: 'Margherita', quantity: 4, revenueEgp: 2560 });
  const scoped = (await get('/api/admin/stats?restaurantId=pizza-31')).body.data;
  assert.equal(scoped.orderCount, 2);
  assert.equal(scoped.revenueEgp, 2560);
});

test('the docs mark all three new routes as admin-only', async () => {
  const { body } = await get('/docs.json', {});
  for (const route of ['/api/admin/orders', '/api/admin/orders/{id}', '/api/admin/stats']) {
    assert.deepEqual(body.paths[route].get.security, [{ AdminKey: [] }]);
  }
});
