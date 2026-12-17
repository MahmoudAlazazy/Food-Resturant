'use strict';

const { isPositiveInt, text } = require('./validators');

/** A whole number from a query string, defaulted when it is absent. */
function paging(raw, field, fallback, min, max) {
  if (raw === undefined) return { value: fallback };
  const number = Number(raw);
  if (!Number.isInteger(number) || number < min || number > max) {
    return { error: { field, message: `must be a whole number from ${min} to ${max}` } };
  }
  return { value: number };
}

/** Query of GET /restaurants and GET /dishes, including the page window. */
function listQuery(query) {
  const errors = [];
  const value = {};
  if (query.q !== undefined) {
    const result = text(query.q, { field: 'q', min: 1, max: 60 });
    if (result.error) errors.push(result.error);
    else value.q = result.value;
  }
  const page = paging(query.page, 'page', 1, 1, 10000);
  if (page.error) errors.push(page.error);
  else value.page = page.value;
  const pageSize = paging(query.pageSize, 'pageSize', 20, 1, 100);
  if (pageSize.error) errors.push(pageSize.error);
  else value.pageSize = pageSize.value;

  for (const key of ['categoryId', 'restaurantId', 'governorateId', 'centerId', 'cuisine']) {
    if (query[key] !== undefined) {
      if (typeof query[key] !== 'string' || query[key].length > 60) {
        errors.push({ field: key, message: 'must be a short string' });
      } else {
        value[key] = query[key];
      }
    }
  }
  return { value, errors };
}

module.exports = { listQuery, isPositiveInt };
