'use strict';

const usersRepository = require('../repositories/users.repository');
const accountRepository = require('../repositories/account.repository');
const tokenService = require('./token.service');
const passwordService = require('./password.service');
const ApiError = require('../errors/ApiError');

/**
 * Accounts live in the users repository. Signing in checks the email and the
 * stored password hash and answers with a token that names that account;
 * registering creates a new one. The code flow is still the demo code so the
 * app can be walked end to end.
 */
const DEMO_CODE = '123456';

const authService = {
  login({ email, password }) {
    const user = usersRepository.byEmail(email);
    const matches = user !== null && passwordService.matches(password, user.passwordHash);
    if (!user || !matches) {
      throw ApiError.unauthorized('invalid_credentials', 'Email or password is not correct');
    }
    return { token: tokenService.issue(user.id), user: accountRepository.profile(user.id) };
  },

  register({ name, email, phone, password }) {
    if (usersRepository.byEmail(email)) {
      throw ApiError.conflict('email_in_use', 'An account with this email already exists');
    }
    const user = usersRepository.insert({
      name,
      email,
      phone: phone ?? null,
      passwordHash: passwordService.hash(password),
    });
    return { token: tokenService.issue(user.id), user: accountRepository.profile(user.id) };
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
