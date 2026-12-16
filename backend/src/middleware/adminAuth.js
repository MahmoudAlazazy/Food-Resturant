'use strict';

const config = require('../config');
const ApiError = require('../errors/ApiError');

/**
 * Guards the admin routes: the caller must send the key from ADMIN_API_KEY in
 * the X-Admin-Key header. With no key configured every admin call is refused,
 * so a forgotten env var can never open the catalog to the world.
 */
function adminAuth(req, res, next) {
  // A signed-in restaurant account already passed its own gate.
  if (req.restaurant) {
    return next();
  }
  if (!config.adminApiKey) {
    return next(
      ApiError.unauthorized(
        'admin_key_not_configured',
        'The admin key is not configured on this server',
      ),
    );
  }
  const provided = req.get('x-admin-key');
  if (!provided || provided !== config.adminApiKey) {
    return next(ApiError.unauthorized('admin_key_invalid', 'A valid X-Admin-Key header is required'));
  }
  return next();
}

module.exports = adminAuth;
