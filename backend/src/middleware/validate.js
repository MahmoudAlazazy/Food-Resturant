'use strict';

const ApiError = require('../errors/ApiError');

/**
 * Runs a DTO validator and replaces req.body / req.query with the clean value.
 * The validator returns { value, errors }; errors become a 400 with details.
 */
function validate(validator, source = 'body') {
  return (req, res, next) => {
    const result = validator(req[source] ?? {});
    if (result.errors.length > 0) {
      return next(
        ApiError.badRequest('validation_failed', 'The request has invalid fields', result.errors),
      );
    }
    req[source] = result.value;
    return next();
  };
}

module.exports = validate;
