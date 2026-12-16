'use strict';

const seed = require('../seed/data');
const passwordService = require('../services/password.service');

/** The seeded account's password, overridable so production sets its own. */
const seedPassword = process.env.DEMO_PASSWORD ?? 'MadarFood2026!';
const seedCredentials = () => ({ passwordHash: passwordService.hash(seedPassword) });

/** A fresh copy of the cart the seed ships with. */
const seedCart = () => seed.cart.map((line) => ({ ...line }));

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
  cart: seedCart(),
  credentials: seedCredentials(),
};

function reset() {
  store.categories = [...seed.categories];
  store.restaurants = [...seed.restaurants];
  store.dishes = [...seed.dishes];
  store.offers = [...seed.offers];
  store.cart = seedCart();
  store.orders = [...seed.orders];
  store.credentials = seedCredentials();
}

module.exports = { store, reset };
