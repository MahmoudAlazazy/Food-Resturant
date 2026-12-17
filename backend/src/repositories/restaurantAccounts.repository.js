'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** Restaurant accounts that can manage the catalog. Only the hash is stored. */
const restaurantAccountsRepository = {
  byEmail(email) {
    const wanted = String(email ?? '').trim().toLowerCase();
    return store.restaurantAccounts.find((account) => account.email === wanted) ?? null;
  },
  byId(id) {
    return store.restaurantAccounts.find((account) => account.id === id) ?? null;
  },
  update(id, patch) {
    const account = this.byId(id);
    if (!account) return null;
    Object.assign(account, patch);
    persist.saveRestaurantAccount(account);
    return account;
  },
  all() {
    return store.restaurantAccounts;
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
    persist.saveRestaurantAccount(account);
    persist.saveCounter('nextRestaurantAccountId', store.nextRestaurantAccountId);
    return account;
  },
};

module.exports = restaurantAccountsRepository;
