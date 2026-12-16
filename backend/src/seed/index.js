'use strict';

const { reset } = require('../repositories/store');
const seed = require('./data');

/**
 * Idempotent seed: the store is rebuilt from the same generated data, so
 * running this again never duplicates a row.
 */
function runSeed() {
  reset();
  return {
    categories: seed.categories.length,
    restaurants: seed.restaurants.length,
    dishes: seed.dishes.length,
    offers: seed.offers.length,
    orders: seed.orders.length,
  };
}

if (require.main === module) {
  // eslint-disable-next-line no-console
  console.log('seeded', runSeed());
}

module.exports = { runSeed };
