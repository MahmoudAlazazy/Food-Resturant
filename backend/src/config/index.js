'use strict';

require('dotenv').config();

/**
 * Reads and checks every environment value once at boot.
 * Nothing else in the codebase reads process.env.
 */
function required(name, fallback) {
  const value = process.env[name] ?? fallback;
  if (value === undefined) {
    throw new Error(`Missing environment variable: ${name}`);
  }
  return value;
}

const config = Object.freeze({
  port: Number(required('PORT', '8080')),
  env: required('NODE_ENV', 'development'),
  apiPrefix: required('API_PREFIX', '/api'),
  corsOrigin: required('CORS_ORIGIN', '*'),
  // Absolute base the seed uses to build its image urls, so the same seed can
  // serve localhost, a preview and production without a code change.
  publicBaseUrl: required('PUBLIC_BASE_URL', 'http://localhost:8080').replace(/\/+$/, ''),
  isProduction: required('NODE_ENV', 'development') === 'production',
  // The key the admin routes require in X-Admin-Key. Empty means the admin
  // routes stay closed: a request without a configured key is refused.
  adminApiKey: process.env.ADMIN_API_KEY ?? '',
  // Signs the session token. A development fallback keeps the local server
  // usable; production must set it, and the server warns when it does not.
  jwtSecret: process.env.JWT_SECRET ?? 'madar-food-development-secret',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN ?? '7d',
  // Postgres. Empty means no database: the API runs on the in-memory seed, which
  // is how the tests run. Production sets it and the store is hydrated from it.
  databaseUrl: process.env.DATABASE_URL ?? '',
});

module.exports = config;
