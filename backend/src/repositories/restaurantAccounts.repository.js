'use strict';

const { store } = require('./store');

/** Restaurant accounts that can manage the catalog. Only the hash is stored. */
const restaurantAccountsRepository = {
  byEmail(email) {
    const wanted = String(email ?? '').trim().toLowerCase();
    return store.restaurantAccounts.find((account) => account.email === wanted) ?? null;
  },
  byId(id) {
    return store.restaurantAccounts.find((account) => account.id === id) ?? null;
  },
  count() {
    return store.restaurantAccounts.length;
  },
  insert({ email, passwordHash, restaurantName, restaurantId }) {
    const account = {
      id: `restaurant-${store.nextRestaurantAccountId}`,
      email: String(email).trim().toLowerCase(),
      passwordHash,
      restaurantName,
      restaurantId,
      createdAt: new Date().toISOString(),
    };
    store.nextRestaurantAccountId += 1;
    store.restaurantAccounts = [...store.restaurantAccounts, account];
    return account;
  },
};

module.exports = restaurantAccountsRepository;
