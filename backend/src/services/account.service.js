'use strict';

const accountRepository = require('../repositories/account.repository');

/** Profile, addresses and cards. */
const accountService = {
  profile(userId) {
    return accountRepository.profile(userId);
  },

  updateProfile(userId, patch) {
    return accountRepository.updateProfile(userId, patch);
  },

  addresses(userId) {
    return accountRepository.addresses(userId);
  },

  paymentMethods(userId) {
    return accountRepository.paymentMethods(userId);
  },
};

module.exports = accountService;
