'use strict';

const catalogRepository = require('../repositories/catalog.repository');
const ApiError = require('../errors/ApiError');

/** Catalog rules: filtering, search and shaping the responses. */
const catalogService = {
  categories() {
    return catalogRepository.categories();
  },

  restaurants({ q, categoryId }) {
    let list = catalogRepository.restaurants();
    if (q) {
      const needle = q.toLowerCase();
      list = list.filter(
        (restaurant) =>
          restaurant.name.toLowerCase().includes(needle) ||
          restaurant.address.toLowerCase().includes(needle),
      );
    }
    if (categoryId) {
      const dishIds = new Set(
        catalogRepository
          .dishes()
          .filter((dish) => dish.categoryId === categoryId)
          .map((dish) => dish.id),
      );
      list = list.filter((restaurant) =>
        restaurant.dishIds.some((dishId) => dishIds.has(dishId)),
      );
    }
    return list;
  },

  restaurant(id) {
    const restaurant = catalogRepository.restaurantById(id);
    if (!restaurant) {
      throw ApiError.notFound('restaurant_not_found', `No restaurant with id ${id}`);
    }
    return {
      ...restaurant,
      menu: restaurant.dishIds
        .map((dishId) => catalogRepository.dishById(dishId))
        .filter(Boolean),
    };
  },

  dishes({ restaurantId, categoryId, q }) {
    let list = catalogRepository.dishes();
    if (restaurantId) {
      list = list.filter((dish) => dish.restaurantId === restaurantId);
    }
    if (categoryId) {
      list = list.filter((dish) => dish.categoryId === categoryId);
    }
    if (q) {
      const needle = q.toLowerCase();
      list = list.filter((dish) => dish.name.toLowerCase().includes(needle));
    }
    return list;
  },

  dish(id) {
    const dish = catalogRepository.dishById(id);
    if (!dish) {
      throw ApiError.notFound('dish_not_found', `No dish with id ${id}`);
    }
    return dish;
  },

  offers() {
    return catalogRepository.offers();
  },

  home() {
    return {
      categories: this.categories(),
      offers: this.offers(),
      popularDishes: catalogRepository.dishes().slice(0, 6),
      nearbyRestaurants: catalogRepository.restaurants().slice(0, 4),
    };
  },
};

module.exports = catalogService;
