'use strict';

const config = require('../config');
const catalogRepository = require('../repositories/catalog.repository');
const catalogWritesRepository = require('../repositories/restaurantCatalog.repository');
const ApiError = require('../errors/ApiError');
const { slug } = require('../domain/slug');
const locationsService = require('./locations.service');

const imageUrl = (folder, id) => `${config.publicBaseUrl}/images/${folder}/${id}.jpg`;

/**
 * Rules for writing the catalog. Every field the app reads keeps its name and
 * type; anything new gets a safe default so an older app never breaks.
 */
const restaurantCatalogService = {
  dishes({ includeHidden, restaurantId }) {
    const dishes = catalogRepository.dishes().filter(
      (dish) => !restaurantId || dish.restaurantId === restaurantId,
    );
    return includeHidden ? dishes : dishes.filter((dish) => dish.isAvailable !== false);
  },

  /** A dish is always created on the restaurant the caller owns, when it owns one. */
  /**
   * Writes a whole menu in one request, for the paper-menu importer.
   *
   * Scoped: the restaurant comes from the token, never from the body, so one
   * merchant cannot write into another's catalogue. Idempotent: a category or
   * dish that already exists under the same name is skipped, so re-running an
   * import after the merchant fixes a row does not double the menu.
   */
  importMenu(payload, owner) {
    const restaurantId = owner?.restaurantId;
    if (!restaurantId) {
      throw ApiError.badRequest('restaurant_required', 'Sign in as a merchant to import a menu');
    }
    const created = { categories: [], dishes: [] };
    const skipped = { categories: [], dishes: [] };
    for (const category of payload.categories) {
      const categoryId = `${restaurantId}-${slug(category.name)}`;
      let existingCategory = catalogRepository.categories().find((row) => row.id === categoryId);
      if (existingCategory && existingCategory.restaurantId !== restaurantId) {
        // A name that collides with another restaurant's id is not ours to touch.
        skipped.categories.push({ name: category.name, reason: 'id_taken' });
        continue;
      }
      if (!existingCategory) {
        existingCategory = this.createCategory(
          { id: categoryId, name: category.name },
          owner,
        );
        created.categories.push({ id: existingCategory.id, name: existingCategory.name });
      } else {
        skipped.categories.push({ id: existingCategory.id, name: existingCategory.name });
      }
      for (const dish of category.dishes) {
        const dishId = `${categoryId}-${slug(dish.name)}`;
        if (catalogRepository.dishById(dishId)) {
          skipped.dishes.push({ id: dishId, name: dish.name });
          continue;
        }
        const saved = this.createDish(
          {
            id: dishId,
            name: dish.name,
            categoryId,
            priceEgp: dish.priceEgp,
            sizes: dish.sizes ?? [],
            description: dish.description ?? '',
            image: dish.image,
          },
          owner,
        );
        created.dishes.push({ id: saved.id, name: saved.name, categoryId });
      }
    }
    return {
      restaurantId,
      categoriesCreated: created.categories.length,
      dishesCreated: created.dishes.length,
      categoriesSkipped: skipped.categories.length,
      dishesSkipped: skipped.dishes.length,
      created,
      skipped,
    };
  },

  createDish(input, owner) {
    if (catalogRepository.dishById(input.id)) {
      throw ApiError.conflict('dish_exists', `A dish with id ${input.id} already exists`);
    }
    if (owner?.restaurantId && input.restaurantId && input.restaurantId !== owner.restaurantId) {
      throw ApiError.badRequest(
        'restaurant_not_found',
        `No restaurant with id ${input.restaurantId}`,
      );
    }
    input.restaurantId =
      owner?.restaurantId ?? input.restaurantId ?? catalogRepository.restaurants()[0].id;
    this.assertRestaurant(input.restaurantId);
    this.assertCategory(input.categoryId);
    const dish = {
      id: input.id,
      restaurantId: input.restaurantId,
      name: input.name,
      categoryId: input.categoryId,
      priceEgp: input.priceEgp,
      oldPriceEgp: input.oldPriceEgp ?? null,
      rating: input.rating ?? 0,
      ratingCount: input.ratingCount ?? 0,
      description: input.description ?? '',
      image: input.image ?? imageUrl('dishes', input.id),
      isAvailable: input.isAvailable ?? true,
      discountPercent: input.discountPercent ?? 0,
      stockQuantity: input.stockQuantity ?? 0,
      unit: input.unit ?? 'Piece',
      isFeatured: input.isFeatured ?? false,
      inStock: input.inStock ?? true,
      calories: input.calories ?? null,
      prepTimeMinutes: input.prepTimeMinutes ?? null,
      tags: input.tags ?? [],
      sizes: input.sizes ?? [],
      sortOrder: input.sortOrder ?? this.nextSortOrder(),
    };
    this.assertPricePair(dish);
    const saved = catalogWritesRepository.insertDish(dish);
    // Keep the restaurant's menu list in step, since that is what the app reads.
    const restaurant = catalogRepository.restaurantById(dish.restaurantId);
    if (restaurant) {
      const dishIds = Array.isArray(restaurant.dishIds) ? restaurant.dishIds : [];
      if (!dishIds.includes(dish.id)) {
        catalogWritesRepository.updateRestaurant(dish.restaurantId, { dishIds: [...dishIds, dish.id] });
      }
    }
    return saved;
  },

  updateDish(id, patch, owner) {
    const existing = catalogRepository.dishById(id);
    if (!existing || (owner?.restaurantId && existing.restaurantId !== owner.restaurantId)) {
      throw ApiError.notFound('dish_not_found', `No dish with id ${id}`);
    }
    if (owner?.restaurantId) delete patch.restaurantId;
    if (patch.restaurantId !== undefined) this.assertRestaurant(patch.restaurantId);
    if (patch.categoryId !== undefined) this.assertCategory(patch.categoryId);
    this.assertPricePair({ ...existing, ...patch });
    return catalogWritesRepository.updateDish(id, patch);
  },

  deleteDish(id, owner) {
    const existing = catalogRepository.dishById(id);
    if (owner?.restaurantId && existing && existing.restaurantId !== owner.restaurantId) {
      throw ApiError.notFound('dish_not_found', `No dish with id ${id}`);
    }
    if (!catalogWritesRepository.deleteDish(id)) {
      throw ApiError.notFound('dish_not_found', `No dish with id ${id}`);
    }
    if (existing) {
      const restaurant = catalogRepository.restaurantById(existing.restaurantId);
      const dishIds = Array.isArray(restaurant?.dishIds) ? restaurant.dishIds : [];
      if (dishIds.includes(id)) {
        catalogWritesRepository.updateRestaurant(existing.restaurantId, {
          dishIds: dishIds.filter((row) => row !== id),
        });
      }
    }
  },

  categories({ includeHidden, restaurantId }) {
    const categories = catalogRepository
      .categories()
      .filter((category) => !restaurantId || category.restaurantId === restaurantId)
      .map((category) => ({
        ...category, image: category.image ?? null, description: category.description ?? '', isActive: category.isActive !== false,
      }));
    return includeHidden ? categories : categories.filter((category) => category.isActive);
  },

  createCategory(input, owner) {
    if (catalogRepository.categories().some((category) => category.id === input.id)) {
      throw ApiError.conflict('category_exists', `A category with id ${input.id} already exists`);
    }
    return catalogWritesRepository.insertCategory({
      id: input.id,
      name: input.name,
      icon: input.icon,
      image: input.image ?? null,
      description: input.description ?? '',
      isActive: input.isActive ?? true,
      restaurantId: owner?.restaurantId ?? input.restaurantId ?? null,
      sortOrder: input.sortOrder ?? this.nextSortOrder(),
    });
  },

  updateCategory(id, patch, owner) {
    const existing = catalogRepository.categories().find((category) => category.id === id);
    if (!existing || (owner?.restaurantId && existing.restaurantId !== owner.restaurantId)) {
      throw ApiError.notFound('category_not_found', `No category with id ${id}`);
    }
    delete patch.restaurantId;
    return catalogWritesRepository.updateCategory(id, patch);
  },

  deleteCategory(id, owner) {
    const existing = catalogRepository.categories().find((category) => category.id === id);
    if (owner?.restaurantId && existing && existing.restaurantId !== owner.restaurantId) {
      throw ApiError.notFound('category_not_found', `No category with id ${id}`);
    }
    const used = catalogRepository.dishes().filter((dish) => dish.categoryId === id);
    if (used.length > 0) {
      throw ApiError.conflict(
        'category_in_use',
        `Category ${id} still has ${used.length} dishes; move or delete them first`,
      );
    }
    if (!catalogWritesRepository.deleteCategory(id)) {
      throw ApiError.notFound('category_not_found', `No category with id ${id}`);
    }
  },

  restaurants({ includeHidden }) {
    const restaurants = catalogRepository.restaurants();
    return includeHidden ? restaurants : restaurants.filter((item) => item.isOpen !== false);
  },

  /** A restaurant always sits in a real center, and that center in the governorate. */
  assertPlace({ governorateId, centerId }) {
    if (!governorateId || !centerId) {
      throw ApiError.badRequest('location_required', 'governorateId and centerId are required');
    }
    const owner = locationsService.assertPair({ governorateId, centerId });
    return { governorateId: owner, centerId };
  },

  createRestaurant(input) {
    if (catalogRepository.restaurantById(input.id)) {
      throw ApiError.conflict('restaurant_exists', `A restaurant with id ${input.id} already exists`);
    }
    const place = this.assertPlace(input);
    return catalogWritesRepository.insertRestaurant({
      id: input.id,
      name: input.name,
      address: input.address,
      rating: input.rating ?? 0,
      ratingCount: input.ratingCount ?? 0,
      deliveryFeeEgp: input.deliveryFeeEgp ?? 0,
      deliveryMinutes: input.deliveryMinutes ?? 30,
      image: input.image ?? imageUrl('restaurants', input.id),
      isOpen: input.isOpen ?? true,
      ...place,
      deliveryTimeLabel: `${input.deliveryMinutes ?? 30} min`,
      dishIds: [],
      sortOrder: input.sortOrder ?? this.nextSortOrder(),
    });
  },

  updateRestaurant(id, patch) {
    const existing = catalogRepository.restaurantById(id);
    if (!existing) {
      throw ApiError.notFound('restaurant_not_found', `No restaurant with id ${id}`);
    }
    const next = { ...patch };
    if (patch.governorateId !== undefined || patch.centerId !== undefined) {
      const place = this.assertPlace({
        governorateId: patch.governorateId ?? existing.governorateId,
        centerId: patch.centerId ?? existing.centerId,
      });
      next.governorateId = place.governorateId;
      next.centerId = place.centerId;
    }
    if (patch.deliveryMinutes !== undefined) {
      next.deliveryTimeLabel = `${patch.deliveryMinutes} min`;
    }
    return catalogWritesRepository.updateRestaurant(id, next);
  },

  deleteRestaurant(id) {
    const dishes = catalogRepository.dishes().filter((dish) => dish.restaurantId === id);
    if (dishes.length > 0) {
      throw ApiError.conflict(
        'restaurant_in_use',
        `Restaurant ${id} still has ${dishes.length} dishes; move or delete them first`,
      );
    }
    if (!catalogWritesRepository.deleteRestaurant(id)) {
      throw ApiError.notFound('restaurant_not_found', `No restaurant with id ${id}`);
    }
  },

  offers({ includeHidden }) {
    return catalogRepository.offers();
  },

  createOffer(input) {
    if (catalogRepository.offers().some((offer) => offer.id === input.id)) {
      throw ApiError.conflict('offer_exists', `An offer with id ${input.id} already exists`);
    }
    if (!catalogRepository.dishById(input.dishId)) {
      throw ApiError.badRequest('dish_not_found', `No dish with id ${input.dishId}`);
    }
    return catalogWritesRepository.insertOffer({
      id: input.id,
      title: input.title,
      subtitle: input.subtitle,
      dishId: input.dishId,
      discountPercent: input.discountPercent ?? 0,
      image: input.image ?? imageUrl('offers', input.id),
    });
  },

  updateOffer(id, patch) {
    if (!catalogRepository.offers().some((offer) => offer.id === id)) {
      throw ApiError.notFound('offer_not_found', `No offer with id ${id}`);
    }
    if (patch.dishId !== undefined && !catalogRepository.dishById(patch.dishId)) {
      throw ApiError.badRequest('dish_not_found', `No dish with id ${patch.dishId}`);
    }
    return catalogWritesRepository.updateOffer(id, patch);
  },

  deleteOffer(id) {
    if (!catalogWritesRepository.deleteOffer(id)) {
      throw ApiError.notFound('offer_not_found', `No offer with id ${id}`);
    }
  },

  assertRestaurant(id) {
    if (!catalogRepository.restaurantById(id)) {
      throw ApiError.badRequest('restaurant_not_found', `No restaurant with id ${id}`);
    }
  },

  assertCategory(id) {
    if (!catalogRepository.categories().some((category) => category.id === id)) {
      throw ApiError.badRequest('category_not_found', `No category with id ${id}`);
    }
  },

  assertPricePair(dish) {
    if (dish.oldPriceEgp !== null && dish.oldPriceEgp !== undefined && dish.oldPriceEgp <= dish.priceEgp) {
      throw ApiError.badRequest(
        'invalid_price_pair',
        'oldPriceEgp must be higher than priceEgp',
      );
    }
  },

  nextSortOrder() {
    const orders = catalogRepository.dishes().map((dish) => dish.sortOrder ?? 0);
    return orders.length === 0 ? 0 : Math.max(...orders) + 1;
  },
};

module.exports = restaurantCatalogService;
