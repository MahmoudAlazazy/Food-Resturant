'use strict';

const ApiError = require('../errors/ApiError');

function notFound(req, res, next) {
  next(ApiError.notFound('route_not_found', `No route for ${req.method} ${req.originalUrl}`));
}

module.exports = notFound;
