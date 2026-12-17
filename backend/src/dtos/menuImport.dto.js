'use strict';

/**
 * The menu importer's write path.
 *
 * A merchant photographs a paper menu, the app reads it, the merchant corrects
 * the table, and then this runs once: every category and every dish in one
 * request, scoped to the restaurant the token belongs to. It is additive and
 * idempotent - a row that already exists under the same name is skipped rather
 * than duplicated, so a re-run after a correction does not double the menu.
 */

const { slug } = require('../domain/slug');

const MAX_CATEGORIES = 40;
const MAX_DISHES = 300;

function importMenu(body) {
  const errors = [];
  const value = { categories: [] };
  if (!Array.isArray(body.categories) || body.categories.length === 0) {
    errors.push({ field: 'categories', message: 'is required' });
    return { value, errors };
  }
  if (body.categories.length > MAX_CATEGORIES) {
    errors.push({ field: 'categories', message: `at most ${MAX_CATEGORIES} categories` });
    return { value, errors };
  }
  let dishCount = 0;
  body.categories.forEach((category, categoryIndex) => {
    const field = `categories[${categoryIndex}]`;
    if (!category || typeof category !== 'object') {
      errors.push({ field, message: 'must be an object' });
      return;
    }
    const name = typeof category.name === 'string' ? category.name.trim() : '';
    if (name.length < 1 || name.length > 60) {
      errors.push({ field: `${field}.name`, message: 'must be between 1 and 60 characters' });
      return;
    }
    const dishes = Array.isArray(category.dishes) ? category.dishes : [];
    if (dishes.length === 0) {
      errors.push({ field: `${field}.dishes`, message: 'must hold at least one dish' });
      return;
    }
    const clean = [];
    dishes.forEach((dish, dishIndex) => {
      dishCount += 1;
      const dishField = `${field}.dishes[${dishIndex}]`;
      if (!dish || typeof dish !== 'object') {
        errors.push({ field: dishField, message: 'must be an object' });
        return;
      }
      const dishName = typeof dish.name === 'string' ? dish.name.trim() : '';
      if (dishName.length < 1 || dishName.length > 80) {
        errors.push({ field: `${dishField}.name`, message: 'must be between 1 and 80 characters' });
        return;
      }
      const price = Number(dish.priceEgp);
      if (!Number.isInteger(price) || price <= 0) {
        errors.push({ field: `${dishField}.priceEgp`, message: 'must be a positive whole number' });
        return;
      }
      let sizes = [];
      if (dish.sizes !== undefined) {
        if (!Array.isArray(dish.sizes) || dish.sizes.length > 8) {
          errors.push({ field: `${dishField}.sizes`, message: 'must be a list of at most 8' });
          return;
        }
        for (const [sizeIndex, size] of dish.sizes.entries()) {
          const label = typeof size?.label === 'string' ? size.label.trim() : '';
          const extra = size?.extraEgp === undefined ? 0 : Number(size.extraEgp);
          if (label.length < 1 || label.length > 40) {
            errors.push({ field: `${dishField}.sizes[${sizeIndex}].label`, message: 'must be between 1 and 40 characters' });
            return;
          }
          if (!Number.isInteger(extra) || extra < 0) {
            errors.push({ field: `${dishField}.sizes[${sizeIndex}].extraEgp`, message: 'must be a whole number of 0 or more' });
            return;
          }
          sizes.push({ label, extraEgp: extra });
        }
      }
      clean.push({
        name: dishName,
        priceEgp: price,
        sizes,
        description: typeof dish.description === 'string' ? dish.description.slice(0, 500) : '',
        image: typeof dish.image === 'string' && dish.image.startsWith('http') ? dish.image : undefined,
      });
    });
    if (clean.length === 0) return;
    value.categories.push({ name, dishes: clean });
  });
  if (dishCount > MAX_DISHES) {
    errors.push({ field: 'categories', message: `at most ${MAX_DISHES} dishes in one import` });
  }
  return { value, errors };
}

module.exports = { importMenu, slug };
