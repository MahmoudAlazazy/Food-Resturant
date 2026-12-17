'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** Ratings a customer leaves on a restaurant. One per customer per restaurant. */
const reviewsRepository = {
  all() {
    return store.reviews;
  },
  byRestaurant(restaurantId) {
    return store.reviews
      .filter((review) => review.restaurantId === restaurantId)
      .sort((a, b) => Date.parse(b.createdAt) - Date.parse(a.createdAt));
  },
  byUserAndRestaurant(userId, restaurantId) {
    return (
      store.reviews.find(
        (review) => review.userId === userId && review.restaurantId === restaurantId,
      ) ?? null
    );
  },
  insert(review) {
    store.reviews = [review, ...store.reviews];
    persist.saveReview(review);
    return review;
  },
  /** Every restaurant's average and count in one pass, keyed by restaurant id.
   *  The reviews are the only source of truth: a stored rating on the restaurant
   *  row is ignored so the card, the detail page and the review list always agree. */
  summaries() {
    const totals = new Map();
    for (const review of store.reviews) {
      const row = totals.get(review.restaurantId) ?? { total: 0, count: 0 };
      row.total += Number(review.rating);
      row.count += 1;
      totals.set(review.restaurantId, row);
    }
    const out = new Map();
    for (const [restaurantId, row] of totals) {
      out.set(restaurantId, {
        rating: Math.round((row.total / row.count) * 10) / 10,
        reviewCount: row.count,
      });
    }
    return out;
  },
  /** Average and count for one restaurant, from the reviews themselves. */
  summary(restaurantId) {
    const rows = store.reviews.filter((review) => review.restaurantId === restaurantId);
    if (rows.length === 0) return { rating: null, reviewCount: 0 };
    const total = rows.reduce((sum, review) => sum + Number(review.rating), 0);
    return { rating: Math.round((total / rows.length) * 10) / 10, reviewCount: rows.length };
  },
};

module.exports = reviewsRepository;
