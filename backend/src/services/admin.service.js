'use strict';

const config = require('../config');
const passwordService = require('./password.service');
const tokenService = require('./token.service');
const catalogRepository = require('../repositories/catalog.repository');
const locationsRepository = require('../repositories/locations.repository');
const reviewsRepository = require('../repositories/reviews.repository');
const ordersRepository = require('../repositories/orders.repository');
const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const { store } = require('../repositories/store');
const ApiError = require('../errors/ApiError');

/** The owner account is one row in the environment, never a users row. */
const OWNER_ID = 'owner';

const startOfMonth = () => {
  const now = new Date();
  return new Date(now.getFullYear(), now.getMonth(), 1).getTime();
};

const timeOf = (value) => {
  const parsed = Date.parse(value ?? '');
  return Number.isNaN(parsed) ? null : parsed;
};

/** One merchant as the owner's tables read it. */
function merchantRow(restaurant, summaries, governorates) {
  const stats = summaries.get(restaurant.id);
  const governorate = governorates.find((row) => row.id === restaurant.governorateId);
  return {
    id: restaurant.id,
    name: restaurant.name,
    address: restaurant.address ?? '',
    cuisine: restaurant.cuisine ?? null,
    governorateId: restaurant.governorateId ?? null,
    governorateName: governorate ? governorate.nameAr ?? governorate.name : null,
    image: restaurant.image ?? null,
    rating: stats ? stats.rating : 0,
    reviewCount: stats ? stats.reviewCount : 0,
    deliveryFeeEgp: restaurant.deliveryFeeEgp ?? 0,
    deliveryMinutes: restaurant.deliveryMinutes ?? 0,
    isOpen: restaurant.isOpen !== false,
    status: restaurant.status ?? 'active',
    suspendedAt: restaurant.suspendedAt ?? null,
  };
}

/**
 * The platform owner's read model. Every number here is a count of rows the
 * database holds: nothing is estimated, and an empty table reads as zero.
 */
const adminService = {
  login({ email, password }) {
    const wanted = String(config.adminEmail).trim().toLowerCase();
    const given = String(email).trim().toLowerCase();
    const matches =
      given === wanted && passwordService.matches(password, config.adminPasswordHash);
    if (!matches) {
      throw ApiError.unauthorized('invalid_credentials', 'Email or password is not correct');
    }
    return {
      token: tokenService.issue(OWNER_ID),
      owner: { id: OWNER_ID, name: config.adminName, email: config.adminEmail },
    };
  },

  stats() {
    const restaurants = catalogRepository.restaurants();
    const summaries = reviewsRepository.summaries();
    const governorates = locationsRepository.governorates();
    const monthStart = startOfMonth();

    // A merchant's creation time lives on its login account, which the seed and
    // every real signup write. A catalog row with no account is not new.
    const accountsByRestaurant = new Map();
    for (const account of restaurantAccountsRepository.all()) {
      if (account.restaurantId) accountsByRestaurant.set(account.restaurantId, account);
    }
    const newMerchants = restaurants.filter((restaurant) => {
      const account = accountsByRestaurant.get(restaurant.id);
      const created = account ? timeOf(account.createdAt) : null;
      return created !== null && created >= monthStart;
    }).length;

    const suspended = restaurants.filter((restaurant) => restaurant.status === 'suspended').length;

    const customers = store.users;
    const newCustomers = customers.filter((user) => {
      const created = timeOf(user.createdAt);
      return created !== null && created >= monthStart;
    }).length;

    const orders = ordersRepository.allForAdmin().map((row) => row.order);
    const weekAgo = Date.now() - 7 * 24 * 3600 * 1000;
    const ordersLast7Days = orders.filter((order) => {
      const placed = timeOf(order.placedAt);
      return placed !== null && placed >= weekAgo;
    }).length;

    const reviewRows = store.reviews;
    const ratingTotal = reviewRows.reduce((sum, review) => sum + Number(review.rating), 0);

    const perGovernorate = new Map();
    for (const restaurant of restaurants) {
      const key = restaurant.governorateId ?? '';
      perGovernorate.set(key, (perGovernorate.get(key) ?? 0) + 1);
    }
    const governorateRows = governorates
      .map((row) => ({ id: row.id, name: row.nameAr ?? row.name, count: perGovernorate.get(row.id) ?? 0 }))
      .sort((a, b) => b.count - a.count);

    const topMerchants = [...restaurants]
      .map((restaurant) => merchantRow(restaurant, summaries, governorates))
      .sort((a, b) => b.reviewCount - a.reviewCount || b.rating - a.rating)
      .slice(0, 6);

    return {
      merchants: {
        total: restaurants.length,
        active: restaurants.length - suspended,
        suspended,
        newThisMonth: newMerchants,
      },
      customers: { total: customers.length, newThisMonth: newCustomers },
      orders: { total: orders.length, last7Days: ordersLast7Days },
      reviews: {
        total: reviewRows.length,
        averageRating: reviewRows.length === 0 ? 0 : Math.round((ratingTotal / reviewRows.length) * 10) / 10,
      },
      governorates: governorateRows,
      topMerchants,
    };
  },
};

module.exports = adminService;
module.exports.merchantRow = merchantRow;
