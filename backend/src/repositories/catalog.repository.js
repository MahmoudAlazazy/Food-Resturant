'use strict';

const { store } = require('./store');

/** Every read the catalog needs. No filtering rules live here. */
const catalogRepository = {
  categories() {
    return store.categories;
  },
  restaurants() {
    return store.restaurants;
  },
  restaurantById(id) {
    return store.restaurants.find((restaurant) => restaurant.id === id) ?? null;
  },
  dishes() {
    return store.dishes;
  },
  dishById(id) {
    return store.dishes.find((dish) => dish.id === id) ?? null;
  },
  offers() {
    return store.offers;
  },
};

module.exports = catalogRepository;
