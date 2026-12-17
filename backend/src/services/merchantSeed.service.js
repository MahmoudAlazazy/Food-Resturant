'use strict';

const fs = require('node:fs');
const path = require('node:path');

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


/**
 * The real photo pool, read from public/images/pool/manifest.json. A dish draws
 * only from its own food kind, and every file there is a photograph: the
 * generated gradient stand-ins this list used to name are deleted.
 */
const POOL_DIR = path.join(__dirname, '..', '..', 'public', 'images', 'pool');
const POOL_MANIFEST = JSON.parse(fs.readFileSync(path.join(POOL_DIR, 'manifest.json'), 'utf8'));
const POOL_FILES = Object.fromEntries(
  Object.entries(POOL_MANIFEST.types)
    .filter(([, rows]) => rows.length > 0)
    .map(([type, rows]) => [type, rows.map((row) => row.file)]),
);

/** Menu-section types whose pool folder has a different name. */
const POOL_ALIAS = { koshary: 'egyptian', sweets: 'dessert', sandwich: 'shawarma', drink: 'drinks' };

/** The pool folder a menu-section type draws from. */
const dirForType = (type) => (POOL_FILES[type] ? type : POOL_ALIAS[type] ?? 'grill');

/** The picture for the nth dish of a type: its own kind, never another's. */
const imageForType = (type, index = 0) => {
  const dir = dirForType(type);
  const files = POOL_FILES[dir];
  return `${config.publicBaseUrl}/images/pool/${dir}/${files[index % files.length]}`;
};

/**
 * Pictures handed out in order inside one restaurant, per food kind: two
 * dishes of the same menu never show the same photograph until that kind's
 * pool runs out. Keyed by restaurant and kind, so one shop's menus can never
 * take the pictures another shop's dishes would get.
 */
function pictureSequence() {
  const handedOut = new Map();
  return (restaurantId, type) => {
    const dir = dirForType(type);
    const key = `${restaurantId}:${dir}`;
    const index = handedOut.get(key) ?? 0;
    handedOut.set(key, index + 1);
    return imageForType(type, index);
  };
}

const DISH_IMAGES = POOL_FILES;

const coverImage = (file) => `${config.publicBaseUrl}/images/restaurants/${file}`;

/**
 * Creates the four demo merchants and their menus. Idempotent: an account that
 * already exists is left alone, and a category or dish id that is taken is
 * skipped, so re-running never duplicates or overwrites a merchant's work.
 */
function seed() {
  const created = { merchants: 0, categories: 0, dishes: 0 };
  const pictureFor = pictureSequence();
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
          image: pictureFor(account.restaurantId, category.type),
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
          image: pictureFor(account.restaurantId, category.type),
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

module.exports = { seed, seedIfEmpty, DEMO_PASSWORD, DISH_IMAGES, imageForType, dirForType, pictureSequence };
