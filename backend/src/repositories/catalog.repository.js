'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** Every read the catalog needs. No filtering rules live here. */
const catalogRepository = {
  categories() {
    return store.categories;
  },
  restaurants() {
    return store.restaurants;
  },
  /** Adds a restaurant owned by a newly registered account. Seeded rows are never touched. */
  insertRestaurant({ id, name }) {
    const restaurant = {
      id,
      name,
      address: '',
      city: '',
      governorate: '',
      center: '',
      rating: null,
      ratingCount: 0,
      deliveryFeeEgp: 200,
      deliveryMinutes: 30,
      deliveryTimeLabel: '30 min',
      isOpen: true,
      image: '',
      dishIds: [],
    };
    store.restaurants = [...store.restaurants, restaurant];
    persist.saveRestaurant(restaurant, 'last');
    return restaurant;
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
