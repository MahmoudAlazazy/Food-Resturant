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
const catalogWritesRepository = require('../repositories/restaurantCatalog.repository');
const text = require('../domain/text');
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
    // No reviews means no rating: null, not zero stars.
    rating: stats && stats.reviewCount > 0 ? stats.rating : null,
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

  /** One page of the merchant table, filtered and sorted the way the panel asks. */
  merchants({ q, page = 1, pageSize = 20, governorateId, status, sort = 'reviews' } = {}) {
    const summaries = reviewsRepository.summaries();
    const governorates = locationsRepository.governorates();
    let rows = catalogRepository.restaurants().map((restaurant) => ({
      ...merchantRow(restaurant, summaries, governorates),
      createdAt: restaurant.createdAt ?? null,
      phone: restaurant.phone ?? '',
    }));

    if (q) {
      rows = rows.filter((row) => text.matches(q, [row.name, row.address, row.phone]));
    }
    if (governorateId) {
      rows = rows.filter((row) => row.governorateId === governorateId);
    }
    if (status) {
      rows = rows.filter((row) => row.status === status);
    }

    const comparators = {
      reviews: (a, b) => b.reviewCount - a.reviewCount || a.name.localeCompare(b.name),
      rating: (a, b) => (b.rating ?? 0) - (a.rating ?? 0) || b.reviewCount - a.reviewCount,
      newest: (a, b) => String(b.createdAt ?? '').localeCompare(String(a.createdAt ?? '')),
    };
    rows.sort(comparators[sort] ?? comparators.reviews);

    const total = rows.length;
    const start = (page - 1) * pageSize;
    const data = rows.slice(start, start + pageSize).map(({ createdAt, phone, ...row }) => row);
    return {
      data,
      meta: {
        page,
        pageSize,
        total,
        totalPages: Math.max(1, Math.ceil(total / pageSize)),
      },
    };
  },

  /**
   * Suspends or restores one merchant. Idempotent: asking for the state it is
   * already in answers with the merchant and changes nothing.
   */
  setMerchantStatus(id, status) {
    const restaurant = catalogRepository.restaurantById(id);
    if (!restaurant) {
      throw ApiError.notFound('merchant_not_found', `No merchant with id ${id}`);
    }
    const suspendedAt = status === 'suspended' ? restaurant.suspendedAt ?? new Date().toISOString() : null;
    const updated = catalogWritesRepository.updateRestaurant(id, { status, suspendedAt });
    const summaries = reviewsRepository.summaries();
    return merchantRow(updated ?? { ...restaurant, status, suspendedAt }, summaries, locationsRepository.governorates());
  },

  /** One page of the customer table, with the order count each one carries. */
  customers({ q, page = 1, pageSize = 20, city, sort = 'newest' } = {}) {
    const ordersByUser = new Map();
    for (const row of ordersRepository.allForAdmin()) {
      ordersByUser.set(row.userId, (ordersByUser.get(row.userId) ?? 0) + 1);
    }
    const profiles = store.users.map((user) => {
      const profile = store.accounts[user.id]?.profile ?? {};
      return {
        id: user.id,
        name: profile.name ?? user.name ?? '',
        email: user.email ?? '',
        phone: profile.phone ?? user.phone ?? '',
        city: profile.city ?? '',
        ordersCount: ordersByUser.get(user.id) ?? 0,
        joinedAt: user.createdAt ?? null,
        status: user.status ?? 'active',
      };
    });

    let rows = profiles;
    if (q) {
      rows = rows.filter((row) => text.matches(q, [row.name, row.email, row.phone]));
    }
    if (city) {
      const wanted = text.normalize(city);
      rows = rows.filter((row) => text.normalize(row.city) === wanted);
    }
    rows.sort(
      sort === 'orders'
        ? (a, b) => b.ordersCount - a.ordersCount || a.name.localeCompare(b.name)
        : (a, b) => String(b.joinedAt ?? '').localeCompare(String(a.joinedAt ?? '')),
    );

    const total = rows.length;
    const start = (page - 1) * pageSize;
    return {
      data: rows.slice(start, start + pageSize),
      meta: { page, pageSize, total, totalPages: Math.max(1, Math.ceil(total / pageSize)) },
    };
  },

  stats() {
    const restaurants = catalogRepository.restaurants();
    const summaries = reviewsRepository.summaries();
    const governorates = locationsRepository.governorates();
    const monthStart = startOfMonth();

    // created_at is a real column since migration 003, backfilled from the login
    // account where one existed. A merchant with no known date is not "new".
    const newMerchants = restaurants.filter((restaurant) => {
      const created = timeOf(restaurant.createdAt);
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
      .sort((a, b) => b.reviewCount - a.reviewCount || (b.rating ?? 0) - (a.rating ?? 0))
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
