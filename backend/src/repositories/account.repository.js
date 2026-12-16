'use strict';

const { store } = require('./store');
const ApiError = require('../errors/ApiError');

/** Profile, addresses and cards of one account. */
const accountRepository = {
  account(userId) {
    const account = store.accounts[userId];
    if (!account) {
      throw ApiError.notFound('account_not_found', 'No such account');
    }
    return account;
  },
  profile(userId) {
    return this.account(userId).profile;
  },
  updateProfile(userId, patch) {
    const account = this.account(userId);
    account.profile = { ...account.profile, ...patch };
    return account.profile;
  },
  addresses(userId) {
    return this.account(userId).addresses;
  },
  paymentMethods(userId) {
    return this.account(userId).paymentMethods;
  },
};

module.exports = accountRepository;
