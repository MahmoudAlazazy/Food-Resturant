'use strict';

const { store } = require('./store');

const accountRepository = {
  profile() {
    return store.profile;
  },
  updateProfile(patch) {
    store.profile = { ...store.profile, ...patch };
    return store.profile;
  },
  addresses() {
    return store.addresses;
  },
  paymentMethods() {
    return store.paymentMethods;
  },
};

module.exports = accountRepository;
