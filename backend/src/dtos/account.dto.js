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

/** Body of POST /me/addresses. */
function address(body) {
  const errors = [];
  const value = {};
  for (const [field, max] of [
    ['label', 40],
    ['line', 120],
    ['city', 60],
  ]) {
    const parsed = text(body[field], { field, max });
    if (parsed.error) errors.push(parsed.error);
    else value[field] = parsed.value;
  }
  return { value, errors };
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

module.exports = { profile, address, paymentMethod };
