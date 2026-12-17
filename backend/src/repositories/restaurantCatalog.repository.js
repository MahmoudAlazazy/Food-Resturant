'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/**
 * Writes for the catalog. Kept beside the read repository so the data layer is
 * the only place that touches the store.
 */
const restaurantCatalogRepository = {
  insertDish(dish) {
    store.dishes = [dish, ...store.dishes];
    persist.saveDish(dish, 'first');
    return dish;
  },
  updateDish(id, patch) {
    const index = store.dishes.findIndex((dish) => dish.id === id);
    if (index === -1) {
      return null;
    }
    store.dishes[index] = { ...store.dishes[index], ...patch };
    persist.saveDish(store.dishes[index]);
    return store.dishes[index];
  },
  deleteDish(id) {
    const before = store.dishes.length;
    const holding = store.restaurants.filter((restaurant) => restaurant.dishIds.includes(id));
    store.dishes = store.dishes.filter((dish) => dish.id !== id);
    store.restaurants = store.restaurants.map((restaurant) => ({
      ...restaurant,
      dishIds: restaurant.dishIds.filter((dishId) => dishId !== id),
    }));
    persist.deleteDish(id);
    // The menu of a restaurant is built from dishIds, so the restaurants that
    // listed the dish are rewritten with the shortened list.
    for (const restaurant of holding) {
      persist.saveRestaurant(
        store.restaurants.find((row) => row.id === restaurant.id),
        'first',
      );
    }
    return store.dishes.length < before;
  },

  insertCategory(category) {
    store.categories = [category, ...store.categories];
    persist.saveCategory(category, 'first');
    return category;
  },
  updateCategory(id, patch) {
    const index = store.categories.findIndex((category) => category.id === id);
    if (index === -1) {
      return null;
    }
    store.categories[index] = { ...store.categories[index], ...patch };
    persist.saveCategory(store.categories[index]);
    return store.categories[index];
  },
  deleteCategory(id) {
    const before = store.categories.length;
    store.categories = store.categories.filter((category) => category.id !== id);
    persist.deleteCategory(id);
    return store.categories.length < before;
  },

  insertRestaurant(restaurant) {
    store.restaurants = [restaurant, ...store.restaurants];
    persist.saveRestaurant(restaurant, 'first');
    return restaurant;
  },
  updateRestaurant(id, patch) {
    const index = store.restaurants.findIndex((restaurant) => restaurant.id === id);
    if (index === -1) {
      return null;
    }
    store.restaurants[index] = { ...store.restaurants[index], ...patch };
    persist.saveRestaurant(store.restaurants[index]);
    return store.restaurants[index];
  },
  deleteRestaurant(id) {
    const before = store.restaurants.length;
    store.restaurants = store.restaurants.filter((restaurant) => restaurant.id !== id);
    persist.deleteRestaurant(id);
    return store.restaurants.length < before;
  },

  insertOffer(offer) {
    store.offers = [offer, ...store.offers];
    persist.saveOffer(offer, 'first');
    return offer;
  },
  updateOffer(id, patch) {
    const index = store.offers.findIndex((offer) => offer.id === id);
    if (index === -1) {
      return null;
    }
    store.offers[index] = { ...store.offers[index], ...patch };
    persist.saveOffer(store.offers[index]);
    return store.offers[index];
  },
  deleteOffer(id) {
    const before = store.offers.length;
    store.offers = store.offers.filter((offer) => offer.id !== id);
    persist.deleteOffer(id);
    return store.offers.length < before;
  },
};

module.exports = restaurantCatalogRepository;
