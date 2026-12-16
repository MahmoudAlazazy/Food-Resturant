'use strict';

const seed = require('../seed/data');

/**
 * In memory store: the seed is loaded once at boot and every repository reads
 * from here. Swapping this file for a database client is the only change the
 * data layer needs.
 */
const store = {
  categories: [...seed.categories],
  restaurants: [...seed.restaurants],
  dishes: [...seed.dishes],
  offers: [...seed.offers],
  profile: { ...seed.profile },
  addresses: [...seed.addresses],
  paymentMethods: [...seed.paymentMethods],
  orders: [...seed.orders],
  cart: [],
};

function reset() {
  store.cart = [];
  store.orders = [...seed.orders];
}

module.exports = { store, reset };
