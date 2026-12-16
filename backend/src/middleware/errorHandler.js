'use strict';

const ApiError = require('../errors/ApiError');
const config = require('../config');

/** Turns anything thrown into the unified error body. */
function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    return next(error);
  }
  const known = error instanceof ApiError;
  const status = known ? error.status : 500;
  const body = {
    error: {
      code: known ? error.code : 'internal_error',
      message: known ? error.message : 'Something went wrong',
      details: known ? error.details : [],
    },
  };
  if (!config.isProduction && !known) {
    body.error.debug = error.message;
  }
  return res.status(status).json(body);
}

module.exports = errorHandler;
