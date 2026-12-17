'use strict';

const catalogRepository = require('../repositories/catalog.repository');
const locationsService = require('./locations.service');
const ApiError = require('../errors/ApiError');
const { withDiscount, applyDiscount } = require('../domain/pricing');

/** A restaurant as the app reads it: the stored rating and the review count. */
const withReviews = (restaurant) => ({
  ...restaurant,
  rating: restaurant.rating ?? 0,
  reviewCount: restaurant.ratingCount ?? 0,
});

/** Catalog rules: filtering, search and shaping the responses. */
const catalogService = {
  categories() {
    return catalogRepository.categories().filter((category) => category.isActive !== false).map((category) => ({
      ...category, image: category.image ?? null, description: category.description ?? '', isActive: true,
    }));
  },

  restaurants({ q, categoryId, governorateId, centerId }) {
    let list = catalogRepository.restaurants();
    const area = locationsService.restaurantIds({ governorateId, centerId });
    if (area) {
      list = list.filter((restaurant) => area.has(restaurant.id));
    }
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
    return list.map(withReviews);
  },

  restaurant(id) {
    const restaurant = catalogRepository.restaurantById(id);
    if (!restaurant) {
      throw ApiError.notFound('restaurant_not_found', `No restaurant with id ${id}`);
    }
    return {
      ...withReviews(restaurant),
      menu: restaurant.dishIds
        .map((dishId) => catalogRepository.dishById(dishId))
        .filter((dish) => Boolean(dish) && dish.isAvailable !== false)
        .map(withDiscount),
    };
  },

  dishes({ restaurantId, categoryId, q, governorateId, centerId }) {
    // A dish the merchant marked unavailable never reaches the app.
    let list = catalogRepository
      .dishes()
      .filter((dish) => dish.isAvailable !== false)
      .map(withDiscount);
    const area = locationsService.restaurantIds({ governorateId, centerId });
    if (area) {
      list = list.filter((dish) => area.has(dish.restaurantId));
    }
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
    return withDiscount(dish);
  },

  offers({ governorateId, centerId } = {}) {
    const area = locationsService.restaurantIds({ governorateId, centerId });
    const offers = catalogRepository.offers();
    if (!area) {
      return offers;
    }
    return offers.filter((offer) => {
      const dish = offer.dishId ? catalogRepository.dishById(offer.dishId) : null;
      return dish ? area.has(dish.restaurantId) : false;
    });
  },

  home({ governorateId, centerId } = {}) {
    const area = locationsService.restaurantIds({ governorateId, centerId });
    const inArea = (restaurantId) => (area ? area.has(restaurantId) : true);
    return {
      categories: this.categories(),
      offers: this.offers({ governorateId, centerId }),
      popularDishes: catalogRepository
        .dishes()
        .filter((dish) => dish.isAvailable !== false && inArea(dish.restaurantId))
        .slice(0, 6)
        .map(withDiscount),
      nearbyRestaurants: catalogRepository
        .restaurants()
        .filter((restaurant) => inArea(restaurant.id))
        .slice(0, 4)
        .map(withReviews),
    };
  },
};

module.exports = catalogService;
