'use strict';

/** Body of POST /user/restaurants/{id}/reviews. */
function createReview(body) {
  const errors = [];
  const value = {};

  const rating = body.rating;
  if (typeof rating !== 'number' || !Number.isInteger(rating) || rating < 1 || rating > 5) {
    errors.push({ field: 'rating', message: 'must be a whole number from 1 to 5' });
  } else {
    value.rating = rating;
  }

  if (body.comment !== undefined && body.comment !== null) {
    if (typeof body.comment !== 'string') {
      errors.push({ field: 'comment', message: 'must be text' });
    } else {
      const comment = body.comment.trim();
      if (comment.length > 500) {
        errors.push({ field: 'comment', message: 'must be at most 500 characters' });
      } else {
        value.comment = comment;
      }
    }
  }

  return { value, errors };
}

module.exports = { createReview };
