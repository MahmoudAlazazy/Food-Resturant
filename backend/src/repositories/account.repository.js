'use strict';

const { store } = require('./store');
const passwordService = require('../services/password.service');

const accountRepository = {
  profile() {
    return store.profile;
  },
  updateProfile(patch) {
    store.profile = { ...store.profile, ...patch };
    return store.profile;
  },
  passwordHash() {
    return store.credentials.passwordHash;
  },
  setPassword(plain) {
    store.credentials = { passwordHash: passwordService.hash(plain) };
  },
  addresses() {
    return store.addresses;
  },
  paymentMethods() {
    return store.paymentMethods;
  },
};

module.exports = accountRepository;
