'use strict';

const tokenService = require('../services/token.service');
const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');
const ApiError = require('../errors/ApiError');

/** Reads the bearer token and puts the restaurant account on the request. */
function restaurantAuth(req, res, next) {
  const header = req.get('authorization') ?? '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return next(
      ApiError.unauthorized('token_missing', 'Sign in to manage the catalog'),
    );
  }
  let id;
  try {
    id = tokenService.verify(token);
  } catch (error) {
    return next(error);
  }
  const account = restaurantAccountsRepository.byId(id);
  if (!account) {
    return next(ApiError.unauthorized('token_invalid', 'The session token is not valid'));
  }
  req.restaurant = account;
  return next();
}

module.exports = restaurantAuth;
