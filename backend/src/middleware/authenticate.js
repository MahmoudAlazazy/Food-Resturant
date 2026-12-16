'use strict';

const tokenService = require('../services/token.service');
const ApiError = require('../errors/ApiError');

/**
 * Requires `Authorization: Bearer <token>` on everything behind it and puts the
 * signed in user on the request. No token, a bad token and an expired token all
 * answer 401 so the app can send the shopper back to the sign in screen.
 */
function authenticate(req, res, next) {
  const header = req.get('authorization') ?? '';
  const [scheme, token] = header.split(' ');
  if (!token || scheme.toLowerCase() !== 'bearer') {
    return next(ApiError.unauthorized('token_missing', 'Sign in to continue'));
  }
  try {
    req.userId = tokenService.verify(token);
    return next();
  } catch (error) {
    return next(error);
  }
}

module.exports = authenticate;
