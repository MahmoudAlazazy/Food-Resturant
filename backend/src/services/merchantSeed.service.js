'use strict';

const config = require('../config');
const { store } = require('../repositories/store');
const { MERCHANTS } = require('../seed/merchants');
const restaurantAuthService = require('./restaurantAuth.service');
const catalogRepository = require('../repositories/catalog.repository');
const locationsRepository = require('../repositories/locations.repository');
const catalogWritesRepository = require('../repositories/restaurantCatalog.repository');

const DEMO_PASSWORD = 'strongpass123';

const slug = (text) =>
  String(text)
    .toLowerCase()
    .replace(/&/g, ' ')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');

/**
 * A merchant's shop needs a real place: the address the POS shows in Settings,
 * and the governorate and centre the app filters by. Resolved from the seeded
 * location tree by name, so the ids can never drift.
 */
function placeOf(merchant) {
  if (!merchant.governorateName || !merchant.centerName) return {};
  const governorate = locationsRepository
    .governorates()
    .find((row) => row.nameAr === merchant.governorateName);
  if (!governorate) return {};
  const center = locationsRepository
    .centers(governorate.id)
    .find((row) => row.nameAr === merchant.centerName);
  return {
    address: merchant.address ?? '',
    city: governorate.nameAr,
    governorate: governorate.nameAr,
    governorateId: governorate.id,
    centerId: center ? center.id : governorate.id,
  };
}

const dishImage = (file) => `${config.publicBaseUrl}/images/dishes/${file}`;

/**
 * Which pictures a dish of each food type may use. A dish only ever draws from
 * its own type, and a type with no photograph falls back to its own neutral
 * placeholder rather than to another dish's picture. Add a real photo to the
 * list and the next seed starts using it.
 */
const DISH_IMAGES = {
  pizza: ['margherita.jpg', 'tikka-pizza.jpg', 'mushroom-pizza.jpg', 'pizza-31-special.jpg'],
  pasta: ['carbonara.jpg', 'arrabbiata.jpg', 'patio-pasta.jpg', 'noodles-bowl.jpg'],
  salad: ['caesar-salad.jpg', 'greek-salad.jpg'],
  grill: ['grilled-chicken.jpg', 'mixed-grill.jpg'],
  sandwich: ['beef-shawarma.jpg', 'chicken-shawarma.jpg', 'patio-burger.jpg'],
  egyptian: ['couscous.jpg', 'chakhchoukha.jpg'],
  burger: ['patio-burger.jpg'],
  bread: ['garlic-bread.jpg'],
  // No photograph ships for these kinds yet, so they get a neutral picture of
  // their own kind instead of a savoury dish that is not theirs.
  drink: ['neutral-drink.png'],
  coffee: ['neutral-coffee.png'],
  dessert: ['neutral-dessert.png'],
  fried: ['neutral-food.png'],
};

const NEUTRAL = 'neutral-food.png';

/** The picture for the nth dish of a type. */
const imageForType = (type, index = 0) => {
  const pool = DISH_IMAGES[type] ?? [NEUTRAL];
  return dishImage(pool[index % pool.length]);
};
const coverImage = (file) => `${config.publicBaseUrl}/images/restaurants/${file}`;

/**
 * Creates the four demo merchants and their menus. Idempotent: an account that
 * already exists is left alone, and a category or dish id that is taken is
 * skipped, so re-running never duplicates or overwrites a merchant's work.
 */
function seed() {
  const created = { merchants: 0, categories: 0, dishes: 0 };
  for (const merchant of MERCHANTS) {
    let account = null;
    if (!store.restaurantAccounts.some((row) => row.email === merchant.email)) {
      account = restaurantAuthService.register({
        restaurantName: merchant.name,
        email: merchant.email,
        password: DEMO_PASSWORD,
      }).account;
      created.merchants += 1;
      // The cover is part of the restaurant record the customer app reads.
      catalogWritesRepository.updateRestaurant(account.restaurantId, {
        image: coverImage(merchant.cover),
      });
    } else {
      account = store.restaurantAccounts.find((row) => row.email === merchant.email);
    }
    const restaurantId = account.restaurantId;
    const dishIds = [];
    for (const category of merchant.categories) {
      const categoryId = `${merchant.key}-${slug(category.name)}`;
      if (!catalogRepository.categories().some((row) => row.id === categoryId)) {
        catalogWritesRepository.insertCategory({
          id: categoryId,
          name: category.name,
          icon: 'food',
          image: imageForType(category.type),
          description: '',
          isActive: true,
          restaurantId,
          sortOrder: 0,
        });
        created.categories += 1;
      }
      category.dishes.forEach((dish, dishIndex) => {
        const dishId = `${categoryId}-${slug(dish.name)}`;
        if (catalogRepository.dishById(dishId)) return;
        catalogWritesRepository.insertDish({
          id: dishId,
          restaurantId,
          name: dish.name,
          categoryId,
          priceEgp: dish.price,
          oldPriceEgp: null,
          rating: 0,
          ratingCount: 0,
          description: dish.description,
          image: imageForType(category.type, dishIndex),
          isAvailable: true,
          discountPercent: 0,
          stockQuantity: 25,
          unit: 'Piece',
          isFeatured: false,
          inStock: true,
          calories: 320,
          prepTimeMinutes: 15,
          tags: [],
          sortOrder: 0,
        });
        dishIds.push(dishId);
        created.dishes += 1;
      });
    }
    // GET /restaurants/:id builds its menu from dishIds, so the record has to
    // carry them, exactly like the demo restaurants that ship with the seed.
    const restaurant = catalogRepository.restaurantById(restaurantId);
    const existing = Array.isArray(restaurant?.dishIds) ? restaurant.dishIds : [];
    catalogWritesRepository.updateRestaurant(restaurantId, {
      dishIds: [...new Set([...existing, ...dishIds])],
    });
  }
  return created;
}

/** Runs at boot: an empty store means a restart wiped the demo data. */
function seedIfEmpty() {
  if (store.restaurantAccounts.length > 0) return { skipped: true };
  return seed();
}

module.exports = { seed, seedIfEmpty, DEMO_PASSWORD, DISH_IMAGES, imageForType };
