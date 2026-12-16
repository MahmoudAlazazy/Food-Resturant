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
  isProduction: required('NODE_ENV', 'development') === 'production',
});

module.exports = config;
