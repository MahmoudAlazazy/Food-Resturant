'use strict';

const { text } = require('./validators');

/** Body of PATCH /restaurant/profile: any part of the shop's own record. */
function update(body) {
  const errors = [];
  const value = {};

  const stringFields = { restaurantName: 60, address: 120, city: 60, image: 400 };
  for (const [field, max] of Object.entries(stringFields)) {
    if (body[field] === undefined) continue;
    const parsed = text(body[field], { field, max });
    if (parsed.error) errors.push(parsed.error);
    else value[field] = parsed.value;
  }

  if (body.deliveryFeeEgp !== undefined) {
    const fee = Number(body.deliveryFeeEgp);
    if (!Number.isInteger(fee) || fee < 0) {
      errors.push({ field: 'deliveryFeeEgp', message: 'must be a whole number of pounds' });
    } else {
      value.deliveryFeeEgp = fee;
    }
  }

  if (body.deliveryMinutes !== undefined) {
    const minutes = Number(body.deliveryMinutes);
    if (!Number.isInteger(minutes) || minutes < 1 || minutes > 240) {
      errors.push({ field: 'deliveryMinutes', message: 'must be between 1 and 240 minutes' });
    } else {
      value.deliveryMinutes = minutes;
    }
  }

  if (body.isOpen !== undefined) {
    if (typeof body.isOpen !== 'boolean') {
      errors.push({ field: 'isOpen', message: 'must be true or false' });
    } else {
      value.isOpen = body.isOpen;
    }
  }

  if (Object.keys(value).length === 0 && errors.length === 0) {
    errors.push({ field: 'body', message: 'send at least one field to update' });
  }
  return { value, errors };
}

module.exports = { update };
