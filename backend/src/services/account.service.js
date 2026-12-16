'use strict';

const accountRepository = require('../repositories/account.repository');

/** Profile, addresses and cards. */
const accountService = {
  profile() {
    return accountRepository.profile();
  },

  updateProfile(patch) {
    return accountRepository.updateProfile(patch);
  },

  addresses() {
    return accountRepository.addresses();
  },

  paymentMethods() {
    return accountRepository.paymentMethods();
  },
};

module.exports = accountService;
