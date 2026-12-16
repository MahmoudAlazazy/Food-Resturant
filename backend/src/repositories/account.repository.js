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
  addAddress(userId, { label, line, city }) {
    const account = this.account(userId);
    const address = {
      id: `address-${account.addresses.length + 1}`,
      userId,
      label,
      line,
      city,
      isDefault: account.addresses.length === 0,
    };
    account.addresses.push(address);
    return address;
  },
  addPaymentMethod(userId, { brand, last4 = '' }) {
    const account = this.account(userId);
    const paymentMethod = {
      id: `card-${account.paymentMethods.length + 1}`,
      userId,
      brand,
      last4,
      isDefault: account.paymentMethods.length === 0,
    };
    account.paymentMethods.push(paymentMethod);
    return paymentMethod;
  },
};

module.exports = accountRepository;
