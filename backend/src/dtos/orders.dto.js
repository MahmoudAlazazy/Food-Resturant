'use strict';

const { isNonEmptyString, isPositiveInt, text } = require('./validators');

/** Body of POST /orders. */
function placeOrder(body) {
  const errors = [];
  const value = {};

  // The restaurant is optional: when the app sends only the dishes, the
  // service takes it from the first dish.
  if (body.restaurantId !== undefined) {
    const restaurant = text(body.restaurantId, { field: 'restaurantId', max: 60 });
    if (restaurant.error) errors.push(restaurant.error);
    else value.restaurantId = restaurant.value;
  }

  if (body.addressId !== undefined) {
    const address = text(body.addressId, { field: 'addressId', max: 60 });
    if (address.error) errors.push(address.error);
    else value.addressId = address.value;
  }

  if (body.paymentMethodId !== undefined) {
    const payment = text(body.paymentMethodId, { field: 'paymentMethodId', max: 60 });
    if (payment.error) errors.push(payment.error);
    else value.paymentMethodId = payment.value;
  }

  if (!Array.isArray(body.items) || body.items.length === 0) {
    errors.push({ field: 'items', message: 'must contain at least one item' });
  } else {
    value.items = body.items.map((item, index) => {
      if (!isNonEmptyString(item.dishId)) {
        errors.push({ field: `items[${index}].dishId`, message: 'is required' });
      }
      if (!isPositiveInt(item.quantity)) {
        errors.push({ field: `items[${index}].quantity`, message: 'must be a positive integer' });
      }
      return { dishId: item.dishId, size: item.size ?? 'Regular', quantity: item.quantity };
    });
  }

  return { value, errors };
}

/** Body of PATCH /restaurant/orders/:id/status. */
function orderStatus(body) {
  const allowed = ['preparing', 'on_the_way', 'delivered'];
  const errors = [];
  if (!allowed.includes(body.status)) {
    errors.push({ field: 'status', message: `must be one of ${allowed.join(', ')}` });
  }
  return { value: { status: body.status }, errors };
}

/** A label the app shows next to the dish, such as Small or Spicy. */
function label(value, { field, max = 40 }) {
  if (value === undefined || value === null) {
    return { value: '' };
  }
  if (typeof value !== 'string') {
    return { error: { field, message: 'must be a string' } };
  }
  const trimmed = value.trim();
  if (trimmed.length > max) {
    return { error: { field, message: `must be at most ${max} characters` } };
  }
  return { value: trimmed };
}

/** Body of PUT /me/cart. Prices are never sent: the catalog owns them. */
function cart(body) {
  const errors = [];
  const value = {};
  if (!Array.isArray(body.lines)) {
    errors.push({ field: 'lines', message: 'must be an array' });
  } else {
    value.lines = body.lines.map((line, index) => {
      if (!isNonEmptyString(line.dishId)) {
        errors.push({ field: `lines[${index}].dishId`, message: 'is required' });
      }
      if (!isPositiveInt(line.quantity)) {
        errors.push({ field: `lines[${index}].quantity`, message: 'must be a positive integer' });
      }
      const size = label(line.size, { field: `lines[${index}].size` });
      if (size.error) errors.push(size.error);
      const variant = label(line.variant, { field: `lines[${index}].variant` });
      if (variant.error) errors.push(variant.error);
      return {
        dishId: line.dishId,
        size: size.value,
        variant: variant.value,
        quantity: line.quantity,
      };
    });
  }
  return { value, errors };
}

/** Query of GET /me/orders. */
function ordersQuery(query) {
  const errors = [];
  const value = {};
  if (query.status !== undefined) {
    if (!['active', 'past'].includes(query.status)) {
      errors.push({ field: 'status', message: 'must be active or past' });
    } else {
      value.status = query.status;
    }
  }
  return { value, errors };
}

module.exports = { placeOrder, cart, ordersQuery, orderStatus };
