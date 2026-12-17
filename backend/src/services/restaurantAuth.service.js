'use strict';

const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const catalogRepository = require('../repositories/catalog.repository');
const { store } = require('../repositories/store');
const persist = require('../db/persist');
const passwordService = require('./password.service');
const tokenService = require('./token.service');
const ApiError = require('../errors/ApiError');

/** Signs a restaurant account in and out. No password is ever echoed back. */
const restaurantAuthService = {
  publicAccount(account) {
    return {
      id: account.id,
      email: account.email,
      restaurantName: account.restaurantName,
      restaurantId: account.restaurantId ?? '',
      createdAt: account.createdAt,
    };
  },

  register({ email, password, restaurantName }) {
    if (restaurantAccountsRepository.byEmail(email)) {
      throw ApiError.conflict('email_in_use', 'An account with this email already exists');
    }
    // Every account owns exactly one restaurant, created here and never shared
    // with the seeded restaurants the shopper app ships with.
    const restaurantId = `restaurant-owner-${store.nextRestaurantId}`;
    store.nextRestaurantId += 1;
    persist.saveCounter('nextRestaurantId', store.nextRestaurantId);
    catalogRepository.insertRestaurant({ id: restaurantId, name: restaurantName });
    const account = restaurantAccountsRepository.insert({
      email,
      passwordHash: passwordService.hash(password),
      restaurantName,
      restaurantId,
    });
    return {
      token: tokenService.issue(account.id),
      account: this.publicAccount(account),
    };
  },

  login({ email, password }) {
    const account = restaurantAccountsRepository.byEmail(email);
    const matches = account !== null && passwordService.matches(password, account.passwordHash);
    if (!account || !matches) {
      throw ApiError.unauthorized('invalid_credentials', 'Email or password is not correct');
    }
    return {
      token: tokenService.issue(account.id),
      account: this.publicAccount(account),
    };
  },

  me(id) {
    const account = restaurantAccountsRepository.byId(id);
    if (!account) {
      throw ApiError.unauthorized('token_invalid', 'The session token is not valid');
    }
    return this.publicAccount(account);
  },
};

module.exports = restaurantAuthService;
