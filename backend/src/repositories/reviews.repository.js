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
  /** Average and count for one restaurant, from the reviews themselves. */
  summary(restaurantId) {
    const rows = store.reviews.filter((review) => review.restaurantId === restaurantId);
    if (rows.length === 0) return { rating: 0, reviewCount: 0 };
    const total = rows.reduce((sum, review) => sum + Number(review.rating), 0);
    return { rating: Math.round((total / rows.length) * 10) / 10, reviewCount: rows.length };
  },
};

module.exports = reviewsRepository;
