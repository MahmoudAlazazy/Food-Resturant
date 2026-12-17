'use strict';

const catalogRepository = require('../repositories/catalog.repository');
const reviewsRepository = require('../repositories/reviews.repository');
const locationsService = require('./locations.service');
const ApiError = require('../errors/ApiError');
const { withDiscount, applyDiscount } = require('../domain/pricing');

/** A restaurant as the app reads it. The rating and the review count come from
 *  the reviews themselves, never from the number stored on the restaurant row,
 *  so a card, its detail page and its review list cannot disagree.
 *  `summaries` is the one-pass map from reviewsRepository.summaries(). */
const withReviews = (restaurant, summaries = reviewsRepository.summaries()) => {
  const stats = summaries.get(restaurant.id);
  return {
    ...restaurant,
    rating: stats ? stats.rating : 0,
    reviewCount: stats ? stats.reviewCount : 0,
    // The platform's suspension is separate from the merchant's own isOpen.
    suspended: restaurant.status === 'suspended',
  };
};

/** Catalog rules: filtering, search and shaping the responses. */
const catalogService = {
  /** The public filter list. A merchant's own menu sections are not filters:
   *  they stay under /api/restaurant/categories for the POS. */
  categories() {
    return catalogRepository
      .categories()
      .filter((category) => category.isActive !== false && !category.restaurantId)
      .map((category) => ({
        ...category,
        image: category.image ?? null,
        description: category.description ?? '',
        isActive: true,
      }));
  },

  /** One page of restaurants plus the window, so a 700-shop list stays small. */
  restaurants({ q, categoryId, governorateId, centerId, page = 1, pageSize = 20 }) {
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
    const summaries = reviewsRepository.summaries();
    return this.page(list.map((restaurant) => withReviews(restaurant, summaries)), page, pageSize);
  },

  /** The slice the caller asked for, with the numbers a client needs to page on. */
  page(rows, page, pageSize) {
    const total = rows.length;
    const totalPages = total === 0 ? 0 : Math.ceil(total / pageSize);
    const start = (page - 1) * pageSize;
    return {
      data: rows.slice(start, start + pageSize),
      meta: { page, pageSize, total, totalPages },
    };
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

  dishes({ restaurantId, categoryId, q, governorateId, centerId, page = 1, pageSize = 20 }) {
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
    return this.page(list, page, pageSize);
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
      nearbyRestaurants: (() => {
        const summaries = reviewsRepository.summaries();
        return catalogRepository
          .restaurants()
          .filter((restaurant) => inArea(restaurant.id))
          .slice(0, 4)
          .map((restaurant) => withReviews(restaurant, summaries));
      })(),
    };
  },
};

module.exports = catalogService;
