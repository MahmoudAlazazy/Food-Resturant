'use strict';

const { isEmail, text } = require('./validators');

/** Body of PATCH /me. */
function profile(body) {
  const errors = [];
  const value = {};
  if (body.name !== undefined) {
    const name = text(body.name, { field: 'name', max: 60 });
    if (name.error) errors.push(name.error);
    else value.name = name.value;
  }
  if (body.email !== undefined) {
    if (!isEmail(body.email)) errors.push({ field: 'email', message: 'must be a valid email' });
    else value.email = body.email;
  }
  if (body.phone !== undefined) {
    const phone = text(body.phone, { field: 'phone', min: 6, max: 24 });
    if (phone.error) errors.push(phone.error);
    else value.phone = phone.value;
  }
  return { value, errors };
}

/** The labels the app offers when a shopper saves an address. */
const ADDRESS_LABELS = ['Home', 'Work', 'Other'];

const MAX_TEXT = { label: 40, line: 120, city: 60, details: 120, notes: 200 };

function optionalText(body, field, errors, value) {
  if (body[field] === undefined) return;
  const raw = typeof body[field] === 'string' ? body[field].trim() : body[field];
  if (typeof raw !== 'string') {
    errors.push({ field, message: 'must be a string' });
    return;
  }
  if (raw.length > MAX_TEXT[field]) {
    errors.push({ field, message: `must be at most ${MAX_TEXT[field]} characters` });
    return;
  }
  value[field] = raw;
}

function coordinate(body, field, errors, value, limit) {
  if (body[field] === undefined || body[field] === null) return;
  const number = Number(body[field]);
  if (!Number.isFinite(number) || number < -limit || number > limit) {
    errors.push({ field, message: `must be a number between -${limit} and ${limit}` });
    return;
  }
  value[field] = number;
}

/**
 * Body of POST /me/addresses and PATCH /me/addresses/:id. A patch may send any
 * part of it; a new address needs the label, the street and the city.
 */
function addressBody(body, { partial }) {
  const errors = [];
  const value = {};
  for (const field of ['label', 'line', 'city']) {
    if (partial && body[field] === undefined) continue;
    const parsed = text(body[field], { field, max: MAX_TEXT[field] });
    if (parsed.error) errors.push(parsed.error);
    else value[field] = parsed.value;
  }
  optionalText(body, 'details', errors, value);
  optionalText(body, 'notes', errors, value);
  coordinate(body, 'lat', errors, value, 90);
  coordinate(body, 'lng', errors, value, 180);
  if ((value.lat === undefined) !== (value.lng === undefined)) {
    errors.push({ field: value.lat === undefined ? 'lat' : 'lng', message: 'needs both lat and lng' });
  }
  if (body.isDefault !== undefined) {
    if (typeof body.isDefault !== 'boolean') {
      errors.push({ field: 'isDefault', message: 'must be true or false' });
    } else {
      value.isDefault = body.isDefault;
    }
  }
  return { value, errors };
}

function address(body) {
  return addressBody(body, { partial: false });
}

function addressPatch(body) {
  return addressBody(body, { partial: true });
}

/** Body of POST /me/payment-methods: cash on delivery or a saved card. */
function paymentMethod(body) {
  const errors = [];
  const brand = text(body.brand, { field: 'brand', max: 40 });
  if (brand.error) errors.push(brand.error);
  const last4 = typeof body.last4 === 'string' ? body.last4.trim() : '';
  if (last4 && !/^\d{4}$/.test(last4)) {
    errors.push({ field: 'last4', message: 'must be 4 digits' });
  }
  return { value: { brand: brand.value, last4 }, errors };
}

/** Body of PATCH /me/payment-methods/:id: rename it or make it the default. */
function paymentMethodPatch(body) {
  const errors = [];
  const value = {};
  if (body.brand !== undefined) {
    const brand = text(body.brand, { field: 'brand', max: 40 });
    if (brand.error) errors.push(brand.error);
    else value.brand = brand.value;
  }
  if (body.isDefault !== undefined) {
    if (typeof body.isDefault !== 'boolean') {
      errors.push({ field: 'isDefault', message: 'must be true or false' });
    } else {
      value.isDefault = body.isDefault;
    }
  }
  return { value, errors };
}

module.exports = {
  profile,
  address,
  addressPatch,
  paymentMethod,
  paymentMethodPatch,
  ADDRESS_LABELS,
};
