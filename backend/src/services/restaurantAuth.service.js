'use strict';

const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const catalogRepository = require('../repositories/catalog.repository');
const restaurantCatalogService = require('./restaurantCatalog.service');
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

  /** The merchant's own record: the account plus the restaurant it runs. */
  profile(id) {
    const account = restaurantAccountsRepository.byId(id);
    if (!account) {
      throw ApiError.unauthorized('token_invalid', 'The session token is not valid');
    }
    return {
      account: this.publicAccount(account),
      restaurant: account.restaurantId
        ? catalogRepository.restaurantById(account.restaurantId)
        : null,
    };
  },

  /** A merchant edits only its own restaurant: the name on the account and the
   *  fields the shopper app shows for the shop. */
  updateProfile(id, patch) {
    const account = restaurantAccountsRepository.byId(id);
    if (!account) {
      throw ApiError.unauthorized('token_invalid', 'The session token is not valid');
    }
    const { restaurantName, ...restaurantPatch } = patch;
    if (restaurantName !== undefined) {
      restaurantAccountsRepository.update(id, { restaurantName });
      // The shop the shopper sees carries the same name.
      restaurantPatch.name = restaurantName;
    }
    const restaurant = account.restaurantId
      ? catalogRepository.restaurantById(account.restaurantId)
      : null;
    if (restaurant && Object.keys(restaurantPatch).length > 0) {
      restaurantCatalogService.updateRestaurant(restaurant.id, restaurantPatch);
    }
    return this.profile(id);
  },
};

module.exports = restaurantAuthService;
