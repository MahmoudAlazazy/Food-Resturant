'use strict';

const catalogRepository = require('../repositories/catalog.repository');
const reviewsRepository = require('../repositories/reviews.repository');
const ordersRepository = require('../repositories/orders.repository');
const locationsService = require('./locations.service');
const ApiError = require('../errors/ApiError');
const { withDiscount, applyDiscount } = require('../domain/pricing');
const { publicUrl } = require('../domain/media');

/** A restaurant as the app reads it. The rating and the review count come from
 *  the reviews themselves, never from the number stored on the restaurant row,
 *  so a card, its detail page and its review list cannot disagree.
 *  `summaries` is the one-pass map from reviewsRepository.summaries(). */
const withReviews = (restaurant, summaries = reviewsRepository.summaries()) => {
  const stats = summaries.get(restaurant.id);
  const reviewCount = stats ? stats.reviewCount : 0;
  return {
    ...restaurant,
    image: publicUrl(restaurant.image),
    // A restaurant nobody has reviewed has no rating at all. Null says that;
    // zero would claim a score of zero stars.
    rating: reviewCount > 0 ? stats.rating : null,
    // One number, in both fields the clients read: the count of reviews.
    ratingCount: reviewCount,
    reviewCount,
    // The platform's suspension is separate from the merchant's own isOpen.
    suspended: restaurant.status === 'suspended',
  };
};

/** A dish as the app reads it. A dish carries no reviews of its own, so it has
 *  no rating: null, and a count of 0, never a number the seed invented. */
const withDish = (dish) => ({ ...withDiscount(dish), rating: null, ratingCount: 0 });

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
        image: publicUrl(category.image),
        description: category.description ?? '',
        isActive: true,
      }));
  },

  /**
   * The cuisines that actually exist on merchant rows, with how many merchants
   * hold each. Derived from the rows: a cuisine appears here because a merchant
   * has it, and disappears when none does.
   */
  cuisines() {
    const counts = new Map();
    for (const restaurant of catalogRepository.restaurants()) {
      const cuisine = String(restaurant.cuisine ?? '').trim();
      if (!cuisine) continue;
      counts.set(cuisine, (counts.get(cuisine) ?? 0) + 1);
    }
    return [...counts.entries()]
      .map(([cuisine, count]) => ({ cuisine, count }))
      .sort((a, b) => b.count - a.count || a.cuisine.localeCompare(b.cuisine));
  },

  /** One page of restaurants plus the window, so a 700-shop list stays small. */
  restaurants({ q, cuisine, categoryId, governorateId, centerId, page = 1, pageSize = 20 }) {
    let list = catalogRepository.restaurants();
    if (cuisine) {
      const wanted = String(cuisine).trim().toLowerCase();
      list = list.filter(
        (restaurant) => String(restaurant.cuisine ?? '').trim().toLowerCase() === wanted,
      );
    }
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
        .map(withDish),
    };
  },

  dishes({ restaurantId, categoryId, q, governorateId, centerId, page = 1, pageSize = 20 }) {
    // A dish the merchant marked unavailable never reaches the app.
    let list = catalogRepository
      .dishes()
      .filter((dish) => dish.isAvailable !== false)
      .map(withDish);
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

  /**
   * The popular-dishes screen.
   *
   * Ranked on two things the database can defend: how many times a dish has
   * actually been ordered, then how many reviews its restaurant has. There is
   * no invented score. With a small order history most dishes tie on the first
   * key, so the restaurant's review volume decides - that is a real signal, not
   * a guess, and it keeps the list stable instead of random.
   */
  popularDishes({ page = 1, pageSize = 20 } = {}) {
    // Counted once: how many orders each dish appears in.
    const ordered = new Map();
    for (const row of ordersRepository.allForAdmin()) {
      for (const item of row.order?.items ?? []) {
        if (!item?.dishId) continue;
        ordered.set(item.dishId, (ordered.get(item.dishId) ?? 0) + 1);
      }
    }
    const summaries = reviewsRepository.summaries();
    const restaurants = new Map(
      catalogRepository.restaurants().map((restaurant) => [restaurant.id, restaurant]),
    );

    // Rank on cheap keys first, and only shape the page that is returned: a
    // full pass through 7,000 dishes per request is what made this slow.
    const ranked = catalogRepository
      .dishes()
      .filter((dish) => dish.isAvailable !== false)
      .map((dish) => {
        const stats = summaries.get(dish.restaurantId);
        return {
          dish,
          orderCount: ordered.get(dish.id) ?? 0,
          // The kitchen's own rating, which is null until somebody reviews it.
          restaurantRating: stats && stats.reviewCount > 0 ? stats.rating : null,
          restaurantReviewCount: stats ? stats.reviewCount : 0,
        };
      })
      .sort(
        (a, b) =>
          b.orderCount - a.orderCount ||
          b.restaurantReviewCount - a.restaurantReviewCount ||
          (b.restaurantRating ?? 0) - (a.restaurantRating ?? 0) ||
          (a.dish.name < b.dish.name ? -1 : a.dish.name > b.dish.name ? 1 : 0),
      );

    const total = ranked.length;
    const start = (page - 1) * pageSize;
    const data = ranked.slice(start, start + pageSize).map((row) => {
      const restaurant = restaurants.get(row.dish.restaurantId);
      return {
        ...withDish(row.dish),
        orderCount: row.orderCount,
        restaurantName: restaurant ? restaurant.name : '',
        restaurantRating: row.restaurantRating,
        restaurantReviewCount: row.restaurantReviewCount,
      };
    });
    return {
      data,
      meta: { page, pageSize, total, totalPages: Math.max(1, Math.ceil(total / pageSize)) },
    };
  },

  dish(id) {
    const dish = catalogRepository.dishById(id);
    if (!dish) {
      throw ApiError.notFound('dish_not_found', `No dish with id ${id}`);
    }
    return withDish(dish);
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
        .map(withDish),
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
