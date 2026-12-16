'use strict';

const accountRepository = require('../repositories/account.repository');
const ApiError = require('../errors/ApiError');
const tokenService = require('./token.service');
const passwordService = require('./password.service');

/**
 * The seeded account is the only one for now. Sign in checks its email and the
 * stored password hash, then hands out a signed session token; registering sets
 * the account's password. The code flow is still the demo code.
 */
const DEMO_CODE = '123456';

const authService = {
  login({ email, password }) {
    const profile = accountRepository.profile();
    const sameEmail = email.toLowerCase() === profile.email.toLowerCase();
    const samePassword = accountRepository.passwordHash() !== undefined
      && passwordService.matches(password, accountRepository.passwordHash());
    if (!sameEmail || !samePassword) {
      throw ApiError.unauthorized('invalid_credentials', 'Email or password is not correct');
    }
    return { token: tokenService.issue(profile.id), user: profile };
  },

  register({ name, email, phone, password }) {
    const profile = accountRepository.updateProfile({ name, email, phone });
    accountRepository.setPassword(password);
    return { token: tokenService.issue(profile.id), user: profile };
  },

  requestReset({ email }) {
    return { email, codeSent: true, devCode: DEMO_CODE };
  },

  verifyCode({ code }) {
    if (code !== DEMO_CODE) {
      throw ApiError.badRequest('invalid_code', 'The code is not correct');
    }
    return { verified: true };
  },

  resetPassword() {
    return { updated: true };
  },
};

module.exports = authService;
