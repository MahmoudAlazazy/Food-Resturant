'use strict';

const STATUSES = ['preparing', 'on_the_way', 'delivered'];

function restaurantScope(query, errors) {
  if (query.restaurantId === undefined) return {};
  if (typeof query.restaurantId !== 'string' || !/^[a-z0-9-]{1,60}$/.test(query.restaurantId)) {
    errors.push({ field: 'restaurantId', message: 'must be a valid restaurant ID' });
    return {};
  }
  return { restaurantId: query.restaurantId };
}

function restaurantOrdersQuery(query) {
  const errors = [];
  const value = restaurantScope(query, errors);
  for (const [field, fallback, max] of [['page', 1, 1000000], ['pageSize', 20, 100]]) {
    const raw = query[field];
    if (raw === undefined) value[field] = fallback;
    else if (typeof raw === 'string' && /^\d+$/.test(raw) && Number(raw) >= 1 && Number(raw) <= max) value[field] = Number(raw);
    else errors.push({ field, message: `must be an integer from 1 to ${max}` });
  }
  if (query.status !== undefined) {
    if (STATUSES.includes(query.status)) value.status = query.status;
    else errors.push({ field: 'status', message: `must be one of ${STATUSES.join(', ')}` });
  }
  return { value, errors };
}

function restaurantStatsQuery(query) {
  const errors = [];
  return { value: restaurantScope(query, errors), errors };
}

module.exports = { STATUSES, restaurantOrdersQuery, restaurantStatsQuery };
