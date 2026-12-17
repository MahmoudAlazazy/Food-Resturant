'use strict';

const crypto = require('node:crypto');
const reviewsRepository = require('../repositories/reviews.repository');
const catalogRepository = require('../repositories/catalog.repository');
const restaurantCatalogRepository = require('../repositories/restaurantCatalog.repository');
const usersRepository = require('../repositories/users.repository');
const accountRepository = require('../repositories/account.repository');
const ApiError = require('../errors/ApiError');

/** How a customer is shown next to a review: first name and last initial. */
function displayName(userId) {
  let name = '';
  try {
    name = accountRepository.profile(userId).name ?? '';
  } catch (_) {
    name = usersRepository.byId(userId)?.name ?? '';
  }
  const parts = String(name).trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return 'Customer';
  if (parts.length === 1) return parts[0];
  return `${parts[0]} ${parts[parts.length - 1].charAt(0).toUpperCase()}.`;
}

/**
 * Reviews of one restaurant, and the aggregate the catalog shows.
 *
 * The average and the count are written onto the restaurant itself whenever a
 * review lands, so every list and detail response carries them without walking
 * the reviews table.
 */
const reviewsService = {
  list(restaurantId) {
    this.restaurant(restaurantId);
    const rows = reviewsRepository.byRestaurant(restaurantId);
    const summary = reviewsRepository.summary(restaurantId);
    return {
      restaurantId,
      // No reviews means no rating at all: null, never a made-up score.
      rating: summary.reviewCount > 0 ? summary.rating : null,
      reviewCount: summary.reviewCount,
      items: rows.map((review) => ({
        id: review.id,
        userId: review.userId,
        userName: displayName(review.userId),
        rating: review.rating,
        comment: review.comment,
        createdAt: review.createdAt,
      })),
    };
  },

  create(userId, restaurantId, { rating, comment }) {
    const restaurant = this.restaurant(restaurantId);
    if (reviewsRepository.byUserAndRestaurant(userId, restaurantId)) {
      throw ApiError.conflict(
        'already_reviewed',
        'You have already rated this restaurant',
      );
    }
    const review = {
      id: `review-${crypto.randomUUID()}`,
      restaurantId,
      userId,
      rating,
      comment: comment ?? '',
      createdAt: new Date().toISOString(),
    };
    reviewsRepository.insert(review);
    const summary = this.refresh(restaurant);
    return {
      review: {
        id: review.id,
        userId: review.userId,
        userName: displayName(review.userId),
        rating: review.rating,
        comment: review.comment,
        createdAt: review.createdAt,
      },
      rating: summary.rating,
      reviewCount: summary.reviewCount,
    };
  },

  /** Writes the current average and count onto the restaurant record. */
  refresh(restaurant) {
    const summary = reviewsRepository.summary(restaurant.id);
    restaurantCatalogRepository.updateRestaurant(restaurant.id, {
      rating: summary.rating,
      ratingCount: summary.reviewCount,
    });
    return summary;
  },

  restaurant(restaurantId) {
    const restaurant = catalogRepository.restaurantById(restaurantId);
    if (!restaurant) {
      throw ApiError.notFound('restaurant_not_found', `No restaurant with id ${restaurantId}`);
    }
    return restaurant;
  },
};

module.exports = reviewsService;
