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

module.exports = { profile };
