'use strict';

const locationsRepository = require('../repositories/locations.repository');
const catalogRepository = require('../repositories/catalog.repository');
const ApiError = require('../errors/ApiError');

/** The location tree the app picks from, and the checks the filters rely on. */
const locationsService = {
  tree() {
    return locationsRepository.governorates().map((governorate) => ({
      ...governorate,
      centers: locationsRepository.centers(governorate.id),
    }));
  },

  governorate(id) {
    const governorate = locationsRepository.governorateById(id);
    if (!governorate) {
      throw ApiError.notFound('governorate_not_found', `No governorate with id ${id}`);
    }
    return governorate;
  },

  center(id) {
    const center = locationsRepository.centerById(id);
    if (!center) {
      throw ApiError.notFound('center_not_found', `No center with id ${id}`);
    }
    return center;
  },

  /**
   * A center only means something inside its own governorate, so a pair that
   * does not match is refused instead of quietly returning nothing.
   */
  assertPair({ governorateId, centerId }) {
    if (centerId && !governorateId) {
      throw ApiError.badRequest(
        'governorate_required',
        'A center is always inside a governorate, so send governorateId with centerId',
      );
    }
    if (governorateId) {
      this.governorate(governorateId);
    }
    if (centerId) {
      const center = this.center(centerId);
      if (governorateId && center.governorateId !== governorateId) {
        throw ApiError.badRequest(
          'center_not_in_governorate',
          `Center ${centerId} is not inside governorate ${governorateId}`,
        );
      }
      return center.governorateId;
    }
    return governorateId;
  },

  /** Restaurants that belong to the picked area, or every restaurant. */
  restaurantIds({ governorateId, centerId }) {
    if (!governorateId && !centerId) {
      return null;
    }
    const governorate = this.assertPair({ governorateId, centerId });
    return new Set(
      catalogRepository
        .restaurants()
        .filter(
          (restaurant) =>
            restaurant.governorateId === governorate &&
            (!centerId || restaurant.centerId === centerId),
        )
        .map((restaurant) => restaurant.id),
    );
  },
};

module.exports = locationsService;
