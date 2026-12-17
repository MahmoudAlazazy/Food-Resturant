'use strict';

const { isEmail, isPositiveInt, isNonEmptyString, text } = require('./validators');

const isUrl = (value) => {
  if (typeof value !== 'string' || value.trim().length === 0) {
    return false;
  }
  try {
    const url = new URL(value.trim());
    return url.protocol === 'http:' || url.protocol === 'https:';
  } catch {
    return false;
  }
};

const isSlug = (value) => typeof value === 'string' && /^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(value);

const isNumberInRange = (value, min, max) =>
  typeof value === 'number' && Number.isFinite(value) && value >= min && value <= max;

function idField(body, errors, required) {
  if (body.id === undefined) {
    if (required) {
      errors.push({ field: 'id', message: 'is required' });
    }
    return undefined;
  }
  if (!isSlug(body.id)) {
    errors.push({ field: 'id', message: 'must be a lowercase slug such as chicken-shawarma' });
    return undefined;
  }
  return body.id;
}

function optionalText(body, errors, field, { min = 1, max = 200 } = {}) {
  if (body[field] === undefined) {
    return undefined;
  }
  const result = text(body[field], { field, min, max });
  if (result.error) {
    errors.push(result.error);
    return undefined;
  }
  return result.value;
}

function optionalUrl(body, errors, field) {
  if (body[field] === undefined) {
    return undefined;
  }
  if (!isUrl(body[field])) {
    errors.push({ field, message: 'must be an http or https url' });
    return undefined;
  }
  return body[field].trim();
}

function optionalInt(body, errors, field, { min = 0, max = 1000000 } = {}) {
  if (body[field] === undefined) {
    return undefined;
  }
  if (!Number.isInteger(body[field]) || body[field] < min || body[field] > max) {
    errors.push({ field, message: `must be an integer between ${min} and ${max}` });
    return undefined;
  }
  return body[field];
}

function optionalDiscount(body, errors) {
  if (body.discountPercent === undefined) {
    return undefined;
  }
  if (body.discountPercent === null) {
    return 0;
  }
  if (!Number.isInteger(body.discountPercent) || body.discountPercent < 0 || body.discountPercent > 100) {
    errors.push({ field: 'discountPercent', message: 'must be an integer between 0 and 100' });
    return undefined;
  }
  return body.discountPercent;
}

function optionalRating(body, errors) {
  if (body.rating === undefined) {
    return undefined;
  }
  if (!isNumberInRange(body.rating, 0, 5)) {
    errors.push({ field: 'rating', message: 'must be a number between 0 and 5' });
    return undefined;
  }
  return body.rating;
}

function optionalTags(body, errors) {
  if (body.tags === undefined) {
    return undefined;
  }
  if (!Array.isArray(body.tags) || body.tags.length > 10) {
    errors.push({ field: 'tags', message: 'must be a list of up to 10 tags' });
    return undefined;
  }
  const tags = [];
  for (const tag of body.tags) {
    if (typeof tag !== 'string' || tag.trim().length === 0 || tag.trim().length > 24) {
      errors.push({ field: 'tags', message: 'each tag must be 1 to 24 characters' });
      return undefined;
    }
    tags.push(tag.trim());
  }
  return tags;
}

function optionalBoolean(body, errors, field) {
  if (body[field] === undefined) {
    return undefined;
  }
  if (typeof body[field] !== 'boolean') {
    errors.push({ field, message: 'must be true or false' });
    return undefined;
  }
  return body[field];
}

/**
 * The sizes a dish is sold in, as the menu writes them: a label and what it
 * adds to the base price. A menu import reads them off the paper menu, so the
 * order the merchant wrote them in is kept.
 */
function sizesField(body, errors) {
  if (body.sizes === undefined) return undefined;
  if (!Array.isArray(body.sizes)) {
    errors.push({ field: 'sizes', message: 'must be a list' });
    return undefined;
  }
  if (body.sizes.length > 8) {
    errors.push({ field: 'sizes', message: 'at most 8 sizes' });
    return undefined;
  }
  const seen = new Set();
  const value = [];
  for (const [index, size] of body.sizes.entries()) {
    if (!size || typeof size !== 'object') {
      errors.push({ field: `sizes[${index}]`, message: 'must be an object' });
      continue;
    }
    const label = text(size.label, { field: `sizes[${index}].label`, min: 1, max: 40 });
    if (label.error) {
      errors.push(label.error);
      continue;
    }
    if (seen.has(label.value.toLowerCase())) {
      errors.push({ field: `sizes[${index}].label`, message: 'is repeated' });
      continue;
    }
    seen.add(label.value.toLowerCase());
    const extra = size.extraEgp === undefined ? 0 : Number(size.extraEgp);
    if (!Number.isInteger(extra) || extra < 0 || extra > 100000) {
      errors.push({
        field: `sizes[${index}].extraEgp`,
        message: 'must be a whole number of 0 or more',
      });
      continue;
    }
    value.push({ label: label.value, extraEgp: extra });
  }
  return value;
}

/** Body of POST /restaurant/products. */
function createDish(body) {
  const errors = [];
  const value = {};
  const id = idField(body, errors, true);
  if (id) value.id = id;
  const name = body.name === undefined ? undefined : text(body.name, { field: 'name', max: 80 });
  if (!name || name.error) {
    errors.push(name?.error ?? { field: 'name', message: 'is required' });
  } else {
    value.name = name.value;
  }
  const category = text(body.categoryId, { field: 'categoryId', max: 60 });
  if (category.error) errors.push(category.error);
  else value.categoryId = category.value;
  if (body.restaurantId !== undefined) {
    const restaurant = text(body.restaurantId, { field: 'restaurantId', max: 60 });
    if (restaurant.error) errors.push(restaurant.error);
    else value.restaurantId = restaurant.value;
  }
  if (!isPositiveInt(body.priceEgp)) {
    errors.push({ field: 'priceEgp', message: 'must be a positive integer' });
  } else {
    value.priceEgp = body.priceEgp;
  }
  const oldPrice = optionalInt(body, errors, 'oldPriceEgp', { min: 1 });
  if (oldPrice !== undefined) value.oldPriceEgp = oldPrice;
  const rating = optionalRating(body, errors);
  if (rating !== undefined) value.rating = rating;
  const ratingCount = optionalInt(body, errors, 'ratingCount');
  if (ratingCount !== undefined) value.ratingCount = ratingCount;
  const description = optionalText(body, errors, 'description', { max: 500 });
  if (description !== undefined) value.description = description;
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  const isAvailable = optionalBoolean(body, errors, 'isAvailable');
  if (isAvailable !== undefined) value.isAvailable = isAvailable;
  const discountPercent = optionalDiscount(body, errors);
  if (discountPercent !== undefined) value.discountPercent = discountPercent;
  const tags = optionalTags(body, errors);
  if (tags !== undefined) value.tags = tags;
  const stockQuantity = optionalInt(body, errors, 'stockQuantity', { min: 0, max: 100000 });
  if (stockQuantity !== undefined) value.stockQuantity = stockQuantity;
  const calories = optionalInt(body, errors, 'calories', { min: 0, max: 5000 });
  if (calories !== undefined) value.calories = calories;
  const prepTimeMinutes = optionalInt(body, errors, 'prepTimeMinutes', { min: 0, max: 600 });
  if (prepTimeMinutes !== undefined) value.prepTimeMinutes = prepTimeMinutes;
  const unit = optionalText(body, errors, 'unit', { max: 20 });
  if (unit !== undefined) value.unit = unit;
  for (const field of ['isFeatured', 'inStock']) {
    const flag = optionalBoolean(body, errors, field);
    if (flag !== undefined) value[field] = flag;
  }
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  const sizes = sizesField(body, errors);
  if (sizes !== undefined) value.sizes = sizes;
  return { value, errors };
}

/** Body of PATCH /restaurant/products/{id}: every field optional, id never changes. */
function updateDish(body) {
  const errors = [];
  const value = {};
  if (body.id !== undefined) {
    errors.push({ field: 'id', message: 'cannot be changed' });
  }
  const name = optionalText(body, errors, 'name', { max: 80 });
  if (name !== undefined) value.name = name;
  for (const field of ['restaurantId', 'categoryId']) {
    const result = body[field] === undefined ? undefined : text(body[field], { field, max: 60 });
    if (result?.error) errors.push(result.error);
    else if (result) value[field] = result.value;
  }
  if (body.priceEgp !== undefined) {
    if (!isPositiveInt(body.priceEgp)) {
      errors.push({ field: 'priceEgp', message: 'must be a positive integer' });
    } else {
      value.priceEgp = body.priceEgp;
    }
  }
  if (body.oldPriceEgp !== undefined) {
    if (body.oldPriceEgp === null) {
      value.oldPriceEgp = null;
    } else {
      const oldPrice = optionalInt(body, errors, 'oldPriceEgp', { min: 1 });
      if (oldPrice !== undefined) value.oldPriceEgp = oldPrice;
    }
  }
  const rating = optionalRating(body, errors);
  if (rating !== undefined) value.rating = rating;
  const ratingCount = optionalInt(body, errors, 'ratingCount');
  if (ratingCount !== undefined) value.ratingCount = ratingCount;
  const description = optionalText(body, errors, 'description', { max: 500 });
  if (description !== undefined) value.description = description;
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  const isAvailable = optionalBoolean(body, errors, 'isAvailable');
  if (isAvailable !== undefined) value.isAvailable = isAvailable;
  const discountPercent = optionalDiscount(body, errors);
  if (discountPercent !== undefined) value.discountPercent = discountPercent;
  const tags = optionalTags(body, errors);
  if (tags !== undefined) value.tags = tags;
  const stockQuantity = optionalInt(body, errors, 'stockQuantity', { min: 0, max: 100000 });
  if (stockQuantity !== undefined) value.stockQuantity = stockQuantity;
  const calories = optionalInt(body, errors, 'calories', { min: 0, max: 5000 });
  if (calories !== undefined) value.calories = calories;
  const prepTimeMinutes = optionalInt(body, errors, 'prepTimeMinutes', { min: 0, max: 600 });
  if (prepTimeMinutes !== undefined) value.prepTimeMinutes = prepTimeMinutes;
  const unit = optionalText(body, errors, 'unit', { max: 20 });
  if (unit !== undefined) value.unit = unit;
  for (const field of ['isFeatured', 'inStock']) {
    const flag = optionalBoolean(body, errors, field);
    if (flag !== undefined) value[field] = flag;
  }
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  const sizes = sizesField(body, errors);
  if (sizes !== undefined) value.sizes = sizes;
  return { value, errors };
}

function categoryMedia(body, value, errors) {
  if (body.image === null) value.image = null;
  else if (body.image !== undefined) {
    const image = optionalUrl(body, errors, 'image');
    if (image && new URL(image).protocol !== 'https:') errors.push({ field: 'image', message: 'must use HTTPS' });
    else if (image) value.image = image;
  }
  if (typeof body.description === 'string' && body.description.trim() === '') value.description = '';
  else {
    const description = optionalText(body, errors, 'description', { max: 500 });
    if (description !== undefined) value.description = description;
  }
  const isActive = optionalBoolean(body, errors, 'isActive');
  if (isActive !== undefined) value.isActive = isActive;
}

/** Body of POST /restaurant/categories. */
function createCategory(body) {
  const errors = [];
  const value = {};
  const id = idField(body, errors, true);
  if (id) value.id = id;
  const name = body.name === undefined ? undefined : text(body.name, { field: 'name', max: 60 });
  if (!name || name.error) {
    errors.push(name?.error ?? { field: 'name', message: 'is required' });
  } else {
    value.name = name.value;
  }
  const icon = body.icon === undefined ? undefined : text(body.icon, { field: 'icon', max: 30 });
  if (!icon || icon.error) {
    errors.push(icon?.error ?? { field: 'icon', message: 'is required' });
  } else {
    value.icon = icon.value;
  }
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  categoryMedia(body, value, errors);
  return { value, errors };
}

function updateCategory(body) {
  const errors = [];
  const value = {};
  if (body.id !== undefined) {
    errors.push({ field: 'id', message: 'cannot be changed' });
  }
  const name = optionalText(body, errors, 'name', { max: 60 });
  if (name !== undefined) value.name = name;
  const icon = optionalText(body, errors, 'icon', { max: 30 });
  if (icon !== undefined) value.icon = icon;
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  categoryMedia(body, value, errors);
  return { value, errors };
}

/** Body of the restaurant fields a merchant edits. */
function createRestaurant(body) {
  const errors = [];
  const value = {};
  const id = idField(body, errors, true);
  if (id) value.id = id;
  for (const [field, max] of [['name', 80], ['address', 160]]) {
    const result = body[field] === undefined ? undefined : text(body[field], { field, max });
    if (!result || result.error) {
      errors.push(result?.error ?? { field, message: 'is required' });
    } else {
      value[field] = result.value;
    }
  }
  const rating = optionalRating(body, errors);
  if (rating !== undefined) value.rating = rating;
  const ratingCount = optionalInt(body, errors, 'ratingCount');
  if (ratingCount !== undefined) value.ratingCount = ratingCount;
  const deliveryFee = optionalInt(body, errors, 'deliveryFeeEgp');
  if (deliveryFee !== undefined) value.deliveryFeeEgp = deliveryFee;
  if (body.deliveryMinutes !== undefined) {
    if (!isPositiveInt(body.deliveryMinutes) || body.deliveryMinutes > 240) {
      errors.push({ field: 'deliveryMinutes', message: 'must be a positive integer up to 240' });
    } else {
      value.deliveryMinutes = body.deliveryMinutes;
    }
  }
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  const isOpen = optionalBoolean(body, errors, 'isOpen');
  if (isOpen !== undefined) value.isOpen = isOpen;
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  const governorateId = optionalText(body, errors, 'governorateId', { max: 40 });
  if (governorateId !== undefined) value.governorateId = governorateId;
  const centerId = optionalText(body, errors, 'centerId', { max: 40 });
  if (centerId !== undefined) value.centerId = centerId;
  return { value, errors };
}

function updateRestaurant(body) {
  const errors = [];
  const value = {};
  if (body.id !== undefined) {
    errors.push({ field: 'id', message: 'cannot be changed' });
  }
  for (const [field, max] of [['name', 80], ['address', 160]]) {
    const result = optionalText(body, errors, field, { max });
    if (result !== undefined) value[field] = result;
  }
  const rating = optionalRating(body, errors);
  if (rating !== undefined) value.rating = rating;
  const ratingCount = optionalInt(body, errors, 'ratingCount');
  if (ratingCount !== undefined) value.ratingCount = ratingCount;
  const deliveryFee = optionalInt(body, errors, 'deliveryFeeEgp');
  if (deliveryFee !== undefined) value.deliveryFeeEgp = deliveryFee;
  if (body.deliveryMinutes !== undefined) {
    if (!isPositiveInt(body.deliveryMinutes) || body.deliveryMinutes > 240) {
      errors.push({ field: 'deliveryMinutes', message: 'must be a positive integer up to 240' });
    } else {
      value.deliveryMinutes = body.deliveryMinutes;
    }
  }
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  const isOpen = optionalBoolean(body, errors, 'isOpen');
  if (isOpen !== undefined) value.isOpen = isOpen;
  const sortOrder = optionalInt(body, errors, 'sortOrder');
  if (sortOrder !== undefined) value.sortOrder = sortOrder;
  return { value, errors };
}

/** Body of POST /admin/offers. */
function createOffer(body) {
  const errors = [];
  const value = {};
  const id = idField(body, errors, true);
  if (id) value.id = id;
  for (const [field, max] of [['title', 80], ['subtitle', 160]]) {
    const result = body[field] === undefined ? undefined : text(body[field], { field, max });
    if (!result || result.error) {
      errors.push(result?.error ?? { field, message: 'is required' });
    } else {
      value[field] = result.value;
    }
  }
  const dishId = body.dishId === undefined ? undefined : text(body.dishId, { field: 'dishId', max: 60 });
  if (!dishId || dishId.error) {
    errors.push(dishId?.error ?? { field: 'dishId', message: 'is required' });
  } else {
    value.dishId = dishId.value;
  }
  if (body.discountPercent !== undefined) {
    if (!Number.isInteger(body.discountPercent) || body.discountPercent < 0 || body.discountPercent > 100) {
      errors.push({ field: 'discountPercent', message: 'must be an integer between 0 and 100' });
    } else {
      value.discountPercent = body.discountPercent;
    }
  }
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  return { value, errors };
}

function updateOffer(body) {
  const errors = [];
  const value = {};
  if (body.id !== undefined) {
    errors.push({ field: 'id', message: 'cannot be changed' });
  }
  for (const [field, max] of [['title', 80], ['subtitle', 160]]) {
    const result = optionalText(body, errors, field, { max });
    if (result !== undefined) value[field] = result;
  }
  const dishId = optionalText(body, errors, 'dishId', { max: 60 });
  if (dishId !== undefined) value.dishId = dishId;
  if (body.discountPercent !== undefined) {
    if (!Number.isInteger(body.discountPercent) || body.discountPercent < 0 || body.discountPercent > 100) {
      errors.push({ field: 'discountPercent', message: 'must be an integer between 0 and 100' });
    } else {
      value.discountPercent = body.discountPercent;
    }
  }
  const image = optionalUrl(body, errors, 'image');
  if (image !== undefined) value.image = image;
  return { value, errors };
}

/** Query of the admin list endpoints. */
function restaurantListQuery(query) {
  const errors = [];
  const value = {};
  if (query.includeHidden !== undefined) {
    if (!['true', 'false'].includes(query.includeHidden)) {
      errors.push({ field: 'includeHidden', message: 'must be true or false' });
    } else {
      value.includeHidden = query.includeHidden === 'true';
    }
  }
  return { value, errors };
}

module.exports = {
  createDish,
  updateDish,
  createCategory,
  updateCategory,
  createRestaurant,
  updateRestaurant,
  createOffer,
  updateOffer,
  restaurantListQuery,
  isEmail,
  isNonEmptyString,
};
