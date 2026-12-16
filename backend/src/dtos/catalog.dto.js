'use strict';

const { isPositiveInt, text } = require('./validators');

/** Query of GET /restaurants and GET /dishes. */
function listQuery(query) {
  const errors = [];
  const value = {};
  if (query.q !== undefined) {
    const result = text(query.q, { field: 'q', min: 1, max: 60 });
    if (result.error) errors.push(result.error);
    else value.q = result.value;
  }
  for (const key of ['categoryId', 'restaurantId', 'governorateId', 'centerId']) {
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
