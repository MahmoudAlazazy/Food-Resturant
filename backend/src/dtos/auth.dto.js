'use strict';

const { isEmail, text } = require('./validators');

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

function register(body) {
  const errors = [];
  const value = {};
  for (const [field, options] of [
    ['name', { field: 'name', max: 60 }],
    ['phone', { field: 'phone', min: 6, max: 24 }],
  ]) {
    const result = text(body[field], options);
    if (result.error) errors.push(result.error);
    else value[field] = result.value;
  }
  if (!isEmail(body.email)) errors.push({ field: 'email', message: 'must be a valid email' });
  else value.email = body.email;
  const password = text(body.password, { field: 'password', min: 8, max: 72 });
  if (password.error) errors.push(password.error);
  else value.password = password.value;
  return { value, errors };
}

function emailOnly(body) {
  const errors = [];
  const value = {};
  if (!isEmail(body.email)) errors.push({ field: 'email', message: 'must be a valid email' });
  else value.email = body.email;
  return { value, errors };
}

function code(body) {
  const errors = [];
  const value = {};
  if (typeof body.code !== 'string' || !/^[0-9]{6}$/.test(body.code)) {
    errors.push({ field: 'code', message: 'must be 6 digits' });
  } else {
    value.code = body.code;
  }
  const email = emailOnly(body);
  errors.push(...email.errors);
  value.email = email.value.email;
  return { value, errors };
}

/** Body of POST /auth/reset-password: the emailed code plus the new password. */
function resetPassword(body) {
  const errors = [];
  const value = {};
  const withCode = code(body);
  errors.push(...withCode.errors);
  value.email = withCode.value.email;
  value.code = withCode.value.code;
  const password = text(body.password, { field: 'password', min: 8, max: 72 });
  if (password.error) errors.push(password.error);
  else value.password = password.value;
  return { value, errors };
}

module.exports = { login, register, emailOnly, code, resetPassword };
