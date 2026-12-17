'use strict';

const tokenService = require('../services/token.service');
const ApiError = require('../errors/ApiError');

/** The one owner account. It is not a users row: it comes from the environment. */
const OWNER_ID = 'owner';

/**
 * Reads the bearer token and proves it belongs to the platform owner.
 * Everything under /api/admin sits behind this, so a shopper or a merchant
 * token can never reach the owner's surface.
 */
function adminAuth(req, res, next) {
  const header = req.get('authorization') ?? '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return next(ApiError.unauthorized('token_missing', 'Sign in to the admin panel'));
  }
  let id;
  try {
    id = tokenService.verify(token);
  } catch (error) {
    return next(error);
  }
  if (id !== OWNER_ID) {
    return next(ApiError.unauthorized('token_invalid', 'The session token is not valid'));
  }
  req.owner = { id: OWNER_ID };
  return next();
}

module.exports = adminAuth;
