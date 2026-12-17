'use strict';

const { publicUrl } = require('./media');

/**
 * The one place a discounted price is calculated. Every response and every
 * stored order goes through here, so the app never re-does the arithmetic.
 */
function applyDiscount(priceEgp, discountPercent) {
  const percent = Number(discountPercent);
  if (!Number.isFinite(percent) || percent <= 0 || percent > 100) {
    return Math.round(priceEgp);
  }
  return Math.round((priceEgp * (100 - percent)) / 100);
}

/** A dish as the app reads it: the catalog price, the discount and the result. */
function withDiscount(dish) {
  const percent = Number.isFinite(dish.discountPercent) ? dish.discountPercent : 0;
  return {
    ...dish,
    image: publicUrl(dish.image),
    discountPercent: percent > 0 && percent <= 100 ? percent : 0,
    finalPriceEgp: applyDiscount(dish.priceEgp, percent),
    sizes: Array.isArray(dish.sizes)
      ? dish.sizes.map((size) => ({
          ...size,
          finalPriceEgp: applyDiscount(dish.priceEgp + (size.extraEgp ?? 0), percent),
        }))
      : dish.sizes,
  };
}

module.exports = { applyDiscount, withDiscount };
