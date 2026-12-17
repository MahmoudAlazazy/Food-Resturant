'use strict';

const { isEmail, text } = require('./validators');

/** The owner's sign-in form. */
function login(body) {
  const errors = [];
  const value = {};
  if (!isEmail(body.email)) errors.push({ field: 'email', message: 'must be a valid email' });
  else value.email = body.email;
  const password = text(body.password, { field: 'password', min: 6, max: 72 });
  if (password.error) errors.push(password.error);
  else value.password = password.value;
  return { value, errors };
}

module.exports = { login };
