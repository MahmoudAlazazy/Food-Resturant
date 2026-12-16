'use strict';

const jwt = require('jsonwebtoken');
const config = require('../config');
const ApiError = require('../errors/ApiError');

/** Issues and checks the session token the app sends as a bearer token. */
const tokenService = {
  issue(userId) {
    return jwt.sign({ sub: userId }, config.jwtSecret, {
      expiresIn: config.jwtExpiresIn,
    });
  },

  /** Returns the user id inside a valid token, or throws a 401. */
  verify(token) {
    try {
      const payload = jwt.verify(token, config.jwtSecret);
      const id = typeof payload === 'object' && payload !== null ? payload.sub : null;
      if (!id) {
        throw ApiError.unauthorized('token_invalid', 'The session token is not valid');
      }
      return id;
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const expired = error.name === 'TokenExpiredError';
      throw ApiError.unauthorized(
        expired ? 'token_expired' : 'token_invalid',
        expired ? 'The session has expired, sign in again' : 'The session token is not valid',
      );
    }
  },
};

module.exports = tokenService;
