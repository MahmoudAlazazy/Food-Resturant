'use strict';

const { store, reset } = require('../repositories/store');
const persist = require('../db/persist');
const seed = require('./data');

/**
 * Idempotent seed: the store is rebuilt from the same generated data and, when
 * a database is configured, written to it in one transaction, so running this
 * again never duplicates a row.
 */
function runSeed() {
  reset();
  persist.writeSeed(store);
  return {
    categories: seed.categories.length,
    restaurants: seed.restaurants.length,
    dishes: seed.dishes.length,
    offers: seed.offers.length,
    orders: seed.orders.length,
  };
}

if (require.main === module) {
  const counts = runSeed();
  persist
    .flush()
    .then(() => require('../db/pool').close())
    .then(
      () => {
        // eslint-disable-next-line no-console
        console.log('seeded', counts);
        process.exit(0);
      },
      (error) => {
        // eslint-disable-next-line no-console
        console.error('seed failed:', error.message);
        process.exit(1);
      },
    );
}

module.exports = { runSeed };
