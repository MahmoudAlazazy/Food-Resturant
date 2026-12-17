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

const PAGE_SIZE_MAX = 100;

/** Shared paging rules: page 1, 20 a page, 100 at most. */
function paging(query, errors, value) {
  const page = query.page === undefined ? 1 : Number(query.page);
  if (!Number.isInteger(page) || page < 1) {
    errors.push({ field: 'page', message: 'must be a whole number of 1 or more' });
  } else {
    value.page = page;
  }
  const pageSize = query.pageSize === undefined ? 20 : Number(query.pageSize);
  if (!Number.isInteger(pageSize) || pageSize < 1 || pageSize > PAGE_SIZE_MAX) {
    errors.push({ field: 'pageSize', message: `must be a whole number between 1 and ${PAGE_SIZE_MAX}` });
  } else {
    value.pageSize = pageSize;
  }
  if (typeof query.q === 'string' && query.q.trim()) value.q = query.q.trim().slice(0, 120);
}

function merchantsQuery(query) {
  const errors = [];
  const value = {};
  paging(query, errors, value);
  if (query.status !== undefined && query.status !== '') {
    if (query.status !== 'active' && query.status !== 'suspended') {
      errors.push({ field: 'status', message: 'must be active or suspended' });
    } else {
      value.status = query.status;
    }
  }
  if (query.sort !== undefined && query.sort !== '') {
    if (!['reviews', 'rating', 'newest'].includes(query.sort)) {
      errors.push({ field: 'sort', message: 'must be reviews, rating or newest' });
    } else {
      value.sort = query.sort;
    }
  }
  if (typeof query.governorateId === 'string' && query.governorateId.trim()) {
    value.governorateId = query.governorateId.trim();
  }
  return { value, errors };
}

function customersQuery(query) {
  const errors = [];
  const value = {};
  paging(query, errors, value);
  if (query.sort !== undefined && query.sort !== '') {
    if (!['newest', 'orders'].includes(query.sort)) {
      errors.push({ field: 'sort', message: 'must be newest or orders' });
    } else {
      value.sort = query.sort;
    }
  }
  if (typeof query.city === 'string' && query.city.trim()) value.city = query.city.trim();
  return { value, errors };
}

/** Suspending and restoring take exactly one status. */
function merchantStatus(body) {
  const errors = [];
  const value = {};
  if (!['suspended', 'active'].includes(body.status)) {
    errors.push({ field: 'status', message: 'must be suspended or active' });
  } else {
    value.status = body.status;
  }
  return { value, errors };
}

module.exports = { login, merchantsQuery, customersQuery, merchantStatus };
