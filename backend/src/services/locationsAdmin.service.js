'use strict';

const locationsRepository = require('../repositories/locations.repository');
const catalogRepository = require('../repositories/catalog.repository');
const locationsService = require('./locations.service');
const ApiError = require('../errors/ApiError');

/** Admin edits of the location tree. */
const locationsAdminService = {
  createGovernorate(input) {
    const id = input.id ?? `gov-${locationsRepository.governorates().length + 1}`;
    if (locationsRepository.governorateById(id)) {
      throw ApiError.conflict('governorate_exists', `A governorate with id ${id} already exists`);
    }
    return locationsRepository.insertGovernorate({
      id,
      nameAr: input.nameAr,
      nameEn: input.nameEn,
      needsReview: false,
    });
  },

  updateGovernorate(id, patch) {
    locationsService.governorate(id);
    return locationsRepository.updateGovernorate(id, patch);
  },

  deleteGovernorate(id) {
    locationsService.governorate(id);
    const restaurants = catalogRepository
      .restaurants()
      .filter((restaurant) => restaurant.governorateId === id);
    if (restaurants.length > 0) {
      throw ApiError.conflict(
        'governorate_in_use',
        `Governorate ${id} still has ${restaurants.length} restaurants; move them first`,
      );
    }
    locationsRepository.deleteGovernorate(id);
  },

  createCenter(input) {
    locationsService.governorate(input.governorateId);
    const id = input.id ?? `${input.governorateId}-c-${Date.now()}`;
    if (locationsRepository.centerById(id)) {
      throw ApiError.conflict('center_exists', `A center with id ${id} already exists`);
    }
    return locationsRepository.insertCenter({
      id,
      governorateId: input.governorateId,
      nameAr: input.nameAr,
      nameEn: input.nameEn,
      unitType: input.unitType ?? 'markaz',
    });
  },

  updateCenter(id, patch) {
    locationsService.center(id);
    if (patch.governorateId) {
      locationsService.governorate(patch.governorateId);
    }
    return locationsRepository.updateCenter(id, patch);
  },

  deleteCenter(id) {
    locationsService.center(id);
    const restaurants = catalogRepository
      .restaurants()
      .filter((restaurant) => restaurant.centerId === id);
    if (restaurants.length > 0) {
      throw ApiError.conflict(
        'center_in_use',
        `Center ${id} still has ${restaurants.length} restaurants; move them first`,
      );
    }
    locationsRepository.deleteCenter(id);
  },
};

module.exports = locationsAdminService;
