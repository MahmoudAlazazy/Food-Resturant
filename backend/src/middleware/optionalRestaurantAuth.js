'use strict';

const tokenService = require('../services/token.service');
const restaurantAccountsRepository = require('../repositories/restaurantAccounts.repository');

/**
 * Puts the restaurant account on the request when a valid bearer token is sent
 * and stays out of the way otherwise, so the admin key still works.
 */
function optionalRestaurantAuth(req, res, next) {
  const header = req.get('authorization') ?? '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return next();
  }
  try {
    const account = restaurantAccountsRepository.byId(tokenService.verify(token));
    if (account) req.restaurant = account;
  } catch (_) {
    /* An invalid token is simply not a restaurant session here. */
  }
  return next();
}

module.exports = optionalRestaurantAuth;
