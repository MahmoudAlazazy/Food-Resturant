'use strict';

const { store } = require('./store');

/**
 * Writes for the catalog. Kept beside the read repository so the data layer is
 * the only place that touches the store.
 */
const adminCatalogRepository = {
  insertDish(dish) {
    store.dishes = [dish, ...store.dishes];
    return dish;
  },
  updateDish(id, patch) {
    const index = store.dishes.findIndex((dish) => dish.id === id);
    if (index === -1) {
      return null;
    }
    store.dishes[index] = { ...store.dishes[index], ...patch };
    return store.dishes[index];
  },
  deleteDish(id) {
    const before = store.dishes.length;
    store.dishes = store.dishes.filter((dish) => dish.id !== id);
    store.restaurants = store.restaurants.map((restaurant) => ({
      ...restaurant,
      dishIds: restaurant.dishIds.filter((dishId) => dishId !== id),
    }));
    return store.dishes.length < before;
  },

  insertCategory(category) {
    store.categories = [category, ...store.categories];
    return category;
  },
  updateCategory(id, patch) {
    const index = store.categories.findIndex((category) => category.id === id);
    if (index === -1) {
      return null;
    }
    store.categories[index] = { ...store.categories[index], ...patch };
    return store.categories[index];
  },
  deleteCategory(id) {
    const before = store.categories.length;
    store.categories = store.categories.filter((category) => category.id !== id);
    return store.categories.length < before;
  },

  insertRestaurant(restaurant) {
    store.restaurants = [restaurant, ...store.restaurants];
    return restaurant;
  },
  updateRestaurant(id, patch) {
    const index = store.restaurants.findIndex((restaurant) => restaurant.id === id);
    if (index === -1) {
      return null;
    }
    store.restaurants[index] = { ...store.restaurants[index], ...patch };
    return store.restaurants[index];
  },
  deleteRestaurant(id) {
    const before = store.restaurants.length;
    store.restaurants = store.restaurants.filter((restaurant) => restaurant.id !== id);
    return store.restaurants.length < before;
  },

  insertOffer(offer) {
    store.offers = [offer, ...store.offers];
    return offer;
  },
  updateOffer(id, patch) {
    const index = store.offers.findIndex((offer) => offer.id === id);
    if (index === -1) {
      return null;
    }
    store.offers[index] = { ...store.offers[index], ...patch };
    return store.offers[index];
  },
  deleteOffer(id) {
    const before = store.offers.length;
    store.offers = store.offers.filter((offer) => offer.id !== id);
    return store.offers.length < before;
  },
};

module.exports = adminCatalogRepository;
