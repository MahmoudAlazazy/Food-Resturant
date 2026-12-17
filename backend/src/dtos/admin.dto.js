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

/**
 * A message the owner sends to one recipient. The body is stored exactly as it
 * was typed: Arabic, line breaks and formatting all survive untouched.
 */
function message(body) {
  const errors = [];
  const value = {};
  if (!['user', 'merchant'].includes(body.recipientType)) {
    errors.push({ field: 'recipientType', message: 'must be user or merchant' });
  } else {
    value.recipientType = body.recipientType;
  }
  const recipientId = text(body.recipientId, { field: 'recipientId', min: 1, max: 120 });
  if (recipientId.error) errors.push(recipientId.error);
  else value.recipientId = recipientId.value;
  const title = text(body.title, { field: 'title', min: 1, max: 120 });
  if (title.error) errors.push(title.error);
  else value.title = title.value;
  const bodyText = text(body.body, { field: 'body', min: 1, max: 2000 });
  if (bodyText.error) errors.push(bodyText.error);
  else value.body = bodyText.value;
  return { value, errors };
}

/**
 * A page the owner rewrites. The body is Arabic prose: it is length-checked and
 * otherwise stored exactly as typed, newlines and all.
 */
function page(body) {
  const errors = [];
  const value = {};
  if (body.title !== undefined) {
    const title = text(body.title, { field: 'title', min: 1, max: 160 });
    if (title.error) errors.push(title.error);
    else value.title = title.value;
  }
  if (body.body !== undefined) {
    if (typeof body.body !== 'string' || body.body.trim() === '' || body.body.length > 20000) {
      errors.push({ field: 'body', message: 'must be text between 1 and 20000 characters' });
    } else {
      value.body = body.body;
    }
  }
  if (body.published !== undefined) {
    if (typeof body.published !== 'boolean') {
      errors.push({ field: 'published', message: 'must be true or false' });
    } else {
      value.published = body.published;
    }
  }
  if (Object.keys(value).length === 0) {
    errors.push({ field: 'body', message: 'send a title, a body or the published flag' });
  }
  return { value, errors };
}

module.exports = { login, merchantsQuery, customersQuery, merchantStatus, message, page };
