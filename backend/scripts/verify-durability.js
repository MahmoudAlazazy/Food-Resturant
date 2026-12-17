'use strict';

/**
 * Proves that the API's data survives a restart.
 *
 *   node scripts/verify-durability.js snapshot <baseUrl> <file>
 *       Creates data through the public API and records what it created.
 *   node scripts/verify-durability.js compare <baseUrl> <file>
 *       Re-reads everything after a restart and reports what is missing.
 *
 * Nothing here touches the database directly: it goes through the same HTTP the
 * app and the POS use, so it proves the API's contract, not just the tables.
 */

const fs = require('node:fs');
const crypto = require('node:crypto');

const [, , mode, baseArg, fileArg] = process.argv;
if (!mode || !baseArg || !fileArg) {
  console.error('usage: verify-durability.js snapshot|compare <baseUrl> <file>');
  process.exit(2);
}
const base = baseArg.replace(/\/+$/, '');
const api = `${base}/api`;

async function call(path, { method = 'GET', body, token, raw } = {}) {
  const headers = {};
  if (token) headers.authorization = `Bearer ${token}`;
  if (body !== undefined && !raw) headers['content-type'] = 'application/json';
  const response = await fetch(path.startsWith('http') ? path : `${api}${path}`, {
    method,
    headers,
    body: raw ?? (body === undefined ? undefined : JSON.stringify(body)),
  });
  const type = response.headers.get('content-type') ?? '';
  if (type.startsWith('image/')) {
    const buffer = Buffer.from(await response.arrayBuffer());
    return { status: response.status, type, hash: crypto.createHash('sha256').update(buffer).digest('hex') };
  }
  const text = await response.text();
  let json = null;
  try {
    json = JSON.parse(text);
  } catch (_) {
    json = { raw: text.slice(0, 200) };
  }
  return { status: response.status, type, json };
}

const ok = (label, condition, detail = '') => ({
  label,
  pass: Boolean(condition),
  detail: condition ? detail : detail || 'failed',
});

async function catalogState() {
  const list = await call('/user/restaurants');
  const restaurants = list.json?.data ?? [];
  const covers = [];
  const menus = {};
  for (const restaurant of restaurants) {
    const cover = await call(restaurant.image);
    covers.push({ id: restaurant.id, status: cover.status, type: cover.type });
    const detail = await call(`/user/restaurants/${restaurant.id}`);
    const dishes = detail.json?.data?.dishes ?? detail.json?.data?.menu ?? [];
    menus[restaurant.id] = {
      dishIds: (restaurant.dishIds ?? []).length,
      menuDishes: Array.isArray(dishes) ? dishes.length : 0,
    };
  }
  const [categories, dishes, offers, locations] = await Promise.all([
    call('/user/categories'),
    call('/user/dishes'),
    call('/user/offers'),
    call('/user/locations'),
  ]);
  const tree = locations.json?.data ?? [];
  return {
    restaurants: restaurants.map((row) => row.id),
    covers,
    menus,
    categories: (categories.json?.data ?? []).length,
    dishes: (dishes.json?.data ?? []).length,
    offers: (offers.json?.data ?? []).length,
    governorates: tree.length,
    centers: tree.reduce((total, row) => total + (row.centers ?? []).length, 0),
  };
}

/** A 1x1 PNG, so the upload has real bytes to keep. */
const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8AAAwAB/AF/6Q0AAAAASUVORK5CYII=',
  'base64',
);

async function snapshot(file) {
  const stamp = Date.now();
  const shopper = { name: 'Durability Check', email: `durability-${stamp}@madar.test`, password: 'durability-pass-1' };
  const checks = [];

  const register = await call('/auth/register', { method: 'POST', body: shopper });
  checks.push(ok('register a shopper', register.status === 201 || register.status === 200, `${register.status}`));
  const token = register.json?.data?.token ?? register.json?.token;

  const profile = await call('/auth/me', {
    method: 'PATCH',
    token,
    body: { phone: '01012345678' },
  });
  checks.push(ok('save the phone in the profile', profile.status === 200, `${profile.status}`));

  const address = await call('/user/addresses', {
    method: 'POST',
    token,
    body: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura' },
  });
  const addressId = address.json?.data?.id;
  checks.push(ok('add an address', address.status === 201 && Boolean(addressId), `${address.status}`));

  const card = await call('/user/payment-methods', {
    method: 'POST',
    token,
    body: { brand: 'Visa', last4: '4242' },
  });
  const cardId = card.json?.data?.id;
  checks.push(ok('add a card', card.status === 201 && Boolean(cardId), `${card.status}`));

  const cart = await call('/user/cart', {
    method: 'PUT',
    token,
    body: { lines: [{ dishId: 'margherita', size: 'Small', quantity: 2 }] },
  });
  checks.push(ok('fill the cart', cart.status === 200, `${cart.status}`));

  const order = await call('/user/orders', {
    method: 'POST',
    token,
    body: {
      restaurantId: 'pizza-31',
      addressId,
      paymentMethodId: cardId,
      items: [{ dishId: 'margherita', size: 'Small', quantity: 2 }],
    },
  });
  const orderId = order.json?.data?.id;
  checks.push(ok('place an order', order.status === 201 && Boolean(orderId), `${order.status}`));

  const merchantLogin = await call('/restaurant/auth/login', {
    method: 'POST',
    body: { email: 'trattoria@madar.test', password: 'strongpass123' },
  });
  const merchantToken = merchantLogin.json?.data?.token ?? merchantLogin.json?.token;
  checks.push(ok('sign in as a seeded merchant', merchantLogin.status === 200, `${merchantLogin.status}`));

  const form = new FormData();
  form.append('file', new Blob([PNG], { type: 'image/png' }), 'durability.png');
  const uploaded = await fetch(`${api}/restaurant/uploads`, {
    method: 'POST',
    headers: { authorization: `Bearer ${merchantToken}` },
    body: form,
  });
  const uploadedJson = await uploaded.json().catch(() => null);
  const uploadUrl = uploadedJson?.data?.url;
  const uploadRead = uploadUrl ? await call(uploadUrl) : { status: 0, hash: null };
  checks.push(ok('upload a product photo', uploaded.status === 201 && uploadRead.status === 200, `${uploaded.status}`));

  const state = await catalogState();
  const record = {
    createdAt: new Date().toISOString(),
    base,
    shopper,
    addressId,
    cardId,
    orderId,
    uploadUrl,
    uploadHash: uploadRead.hash,
    catalog: state,
    checks,
  };
  fs.writeFileSync(file, JSON.stringify(record, null, 2));
  report(checks);
  console.log(`snapshot written to ${file}`);
  if (checks.some((check) => !check.pass)) process.exitCode = 1;
}

async function compare(file) {
  const before = JSON.parse(fs.readFileSync(file, 'utf8'));
  const checks = [];

  const login = await call('/auth/login', {
    method: 'POST',
    body: { email: before.shopper.email, password: before.shopper.password },
  });
  const token = login.json?.data?.token ?? login.json?.token;
  checks.push(ok('the shopper can still sign in', login.status === 200 && Boolean(token), `${login.status}`));

  const profile = await call('/auth/me', { token });
  checks.push(ok('the profile kept its phone', profile.json?.data?.phone === '01012345678', JSON.stringify(profile.json?.data?.phone)));

  const addresses = await call('/user/addresses', { token });
  checks.push(
    ok(
      'the saved address is still there',
      (addresses.json?.data ?? []).some((row) => row.id === before.addressId),
      `${(addresses.json?.data ?? []).length} address(es)`,
    ),
  );

  const cards = await call('/user/payment-methods', { token });
  checks.push(
    ok(
      'the saved card is still there',
      (cards.json?.data ?? []).some((row) => row.id === before.cardId),
      `${(cards.json?.data ?? []).length} card(s)`,
    ),
  );

  const orders = await call('/user/orders', { token });
  const order = (orders.json?.data ?? []).find((row) => row.id === before.orderId);
  checks.push(ok('the order is still there', Boolean(order), order ? order.status : 'missing'));
  checks.push(ok('the order kept its lines and total', Boolean(order) && order.items?.length === 1 && Number(order.totalEgp) > 0, order ? `${order.totalEgp}` : 'missing'));

  const upload = before.uploadUrl ? await call(before.uploadUrl) : { status: 0, hash: null };
  checks.push(ok('the uploaded photo still serves', upload.status === 200 && upload.hash === before.uploadHash, `${upload.status}`));

  const state = await catalogState();
  checks.push(ok('the same restaurants come back', JSON.stringify(state.restaurants) === JSON.stringify(before.catalog.restaurants), `${state.restaurants.length}`));
  const coversOk = state.covers.filter((row) => row.status === 200 && String(row.type).startsWith('image/')).length;
  checks.push(ok('every cover still returns an image', coversOk === state.covers.length, `${coversOk}/${state.covers.length}`));
  const menusOk = Object.entries(before.catalog.menus).filter(([id, menu]) => menu.menuDishes > 0 && state.menus[id]?.menuDishes === menu.menuDishes).length;
  checks.push(ok('every restaurant keeps its menu', menusOk === Object.keys(before.catalog.menus).length, `${menusOk}/${Object.keys(before.catalog.menus).length}`));
  checks.push(
    ok(
      'the catalog counts match',
      state.categories === before.catalog.categories &&
        state.dishes === before.catalog.dishes &&
        state.offers === before.catalog.offers &&
        state.governorates === before.catalog.governorates &&
        state.centers === before.catalog.centers,
      `categories ${state.categories}, dishes ${state.dishes}, offers ${state.offers}, governorates ${state.governorates}, centers ${state.centers}`,
    ),
  );

  report(checks);
  if (checks.some((check) => !check.pass)) process.exitCode = 1;
}

function report(checks) {
  for (const check of checks) {
    console.log(`${check.pass ? 'PASS' : 'FAIL'}  ${check.label}${check.detail ? ` (${check.detail})` : ''}`);
  }
  const failed = checks.filter((check) => !check.pass).length;
  console.log(`\n${checks.length - failed}/${checks.length} checks passed`);
}

(mode === 'snapshot' ? snapshot(fileArg) : compare(fileArg)).catch((error) => {
  console.error(error);
  process.exit(1);
});
