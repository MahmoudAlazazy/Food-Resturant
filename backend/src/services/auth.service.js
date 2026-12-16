'use strict';

const accountRepository = require('../repositories/account.repository');
const ApiError = require('../errors/ApiError');

/**
 * Stand in for real auth: the generated account is the only one, and the
 * verification code is returned by the API in development so the app can be
 * tested end to end. Replace with a token issuer before any real launch.
 */
const DEMO_CODE = '123456';

const authService = {
  login({ email, password }) {
    const profile = accountRepository.profile();
    if (email.toLowerCase() !== profile.email.toLowerCase() || password.length < 6) {
      throw ApiError.unauthorized('invalid_credentials', 'Email or password is not correct');
    }
    return { token: 'demo-token', user: profile };
  },

  register({ name, email, phone }) {
    const profile = accountRepository.updateProfile({ name, email, phone });
    return { token: 'demo-token', user: profile };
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
