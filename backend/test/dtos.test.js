'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const authDto = require('../src/dtos/auth.dto');
const ordersDto = require('../src/dtos/orders.dto');

test('register accepts a complete body and trims the name', () => {
  const { value, errors } = authDto.register({
    name: '  Amine ',
    email: 'amine@madar.food',
    phone: '+213550123456',
    password: 'MadarFood2026!',
  });
  assert.deepEqual(errors, []);
  assert.equal(value.name, 'Amine');
});

test('register reports every missing field at once', () => {
  const { errors } = authDto.register({});
  const fields = errors.map((error) => error.field).sort();
  assert.deepEqual(fields, ['email', 'name', 'password']);
});

test('register takes an account with no phone', () => {
  const { value, errors } = authDto.register({
    name: 'Amine',
    email: 'amine@madar.food',
    password: 'MadarFood2026!',
  });
  assert.deepEqual(errors, []);
  assert.equal(value.phone, null);
});

test('register still refuses a phone that is too short', () => {
  const { errors } = authDto.register({
    name: 'Amine',
    email: 'amine@madar.food',
    phone: '123',
    password: 'MadarFood2026!',
  });
  assert.deepEqual(errors, [{ field: 'phone', message: 'must be between 6 and 24 characters' }]);
});

test('register refuses a short password', () => {
  const { errors } = authDto.register({
    name: 'Amine',
    email: 'amine@madar.food',
    phone: '+213550123456',
    password: 'short',
  });
  assert.deepEqual(errors, [
    { field: 'password', message: 'must be between 8 and 72 characters' },
  ]);
});

test('login needs a valid email and a password of at least six characters', () => {
  assert.deepEqual(authDto.login({ email: 'nope', password: '123' }).errors.map((e) => e.field), [
    'email',
    'password',
  ]);
  assert.deepEqual(authDto.login({ email: 'a@b.co', password: '123456' }).errors, []);
});

test('placeOrder keeps the optional ids out of the value when they are absent', () => {
  const { value, errors } = ordersDto.placeOrder({
    items: [{ dishId: 'margherita', quantity: 2 }],
  });
  assert.deepEqual(errors, []);
  assert.equal(value.restaurantId, undefined);
  assert.deepEqual(value.items, [{ dishId: 'margherita', size: 'Regular', quantity: 2 }]);
});

test('placeOrder refuses an empty basket and a bad quantity', () => {
  assert.deepEqual(ordersDto.placeOrder({ items: [] }).errors, [
    { field: 'items', message: 'must contain at least one item' },
  ]);
  const { errors } = ordersDto.placeOrder({
    items: [{ dishId: 'margherita', quantity: 0 }, { quantity: 1 }],
  });
  assert.deepEqual(errors.map((error) => error.field), [
    'items[0].quantity',
    'items[1].dishId',
  ]);
});

test('orderStatus accepts the three order states only', () => {
  for (const status of ['preparing', 'on_the_way', 'delivered']) {
    assert.deepEqual(ordersDto.orderStatus({ status }).errors, []);
  }
  assert.deepEqual(ordersDto.orderStatus({ status: 'shipped' }).errors, [
    { field: 'status', message: 'must be one of preparing, on_the_way, delivered' },
  ]);
});

test('ordersQuery only accepts the two buckets', () => {
  assert.deepEqual(ordersDto.ordersQuery({ status: 'past' }).value, { status: 'past' });
  assert.deepEqual(ordersDto.ordersQuery({ status: 'all' }).errors, [
    { field: 'status', message: 'must be active or past' },
  ]);
});

test('cart accepts size and variant labels and trims them', () => {
  const { value, errors } = ordersDto.cart({
    lines: [{ dishId: 'margherita', size: ' Small ', variant: ' Classic ', quantity: 2 }],
  });
  assert.deepEqual(errors, []);
  assert.deepEqual(value.lines, [
    { dishId: 'margherita', size: 'Small', variant: 'Classic', quantity: 2 },
  ]);
});

test('cart keeps missing labels empty instead of inventing a size', () => {
  const { value } = ordersDto.cart({ lines: [{ dishId: 'chicken-shawarma', quantity: 1 }] });
  assert.equal(value.lines[0].size, '');
  assert.equal(value.lines[0].variant, '');
});

test('cart reports a bad line, a bad quantity and a bad label together', () => {
  const { errors } = ordersDto.cart({
    lines: [{ dishId: '', quantity: 0, size: 'x'.repeat(41) }],
  });
  assert.deepEqual(
    errors.map((error) => error.field),
    ['lines[0].dishId', 'lines[0].quantity', 'lines[0].size'],
  );
});

test('cart refuses a body that is not a list of lines', () => {
  assert.deepEqual(ordersDto.cart({ lines: 'nope' }).errors, [
    { field: 'lines', message: 'must be an array' },
  ]);
});
