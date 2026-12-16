'use strict';

const isEmail = (value) =>
  typeof value === 'string' && /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(value.trim());

/** Body of POST /restaurant/auth/register. */
function register(body) {
  const errors = [];
  const email = typeof body.email === 'string' ? body.email.trim().toLowerCase() : '';
  const password = typeof body.password === 'string' ? body.password : '';
  const restaurantName = typeof body.restaurantName === 'string' ? body.restaurantName.trim() : '';
  if (!isEmail(email)) {
    errors.push({ field: 'email', message: 'must be a valid email address' });
  }
  if (password.length < 8 || password.length > 128) {
    errors.push({ field: 'password', message: 'must be 8 to 128 characters' });
  }
  if (restaurantName.length < 2 || restaurantName.length > 80) {
    errors.push({ field: 'restaurantName', message: 'must be 2 to 80 characters' });
  }
  return { value: { email, password, restaurantName }, errors };
}

/** Body of POST /restaurant/auth/login. */
function login(body) {
  const errors = [];
  const email = typeof body.email === 'string' ? body.email.trim().toLowerCase() : '';
  const password = typeof body.password === 'string' ? body.password : '';
  if (!isEmail(email)) {
    errors.push({ field: 'email', message: 'must be a valid email address' });
  }
  if (password.length === 0) {
    errors.push({ field: 'password', message: 'is required' });
  }
  return { value: { email, password }, errors };
}

module.exports = { register, login };
