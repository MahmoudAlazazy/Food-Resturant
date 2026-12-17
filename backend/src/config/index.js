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
  // Signs the session token. A development fallback keeps the local server
  // usable; production must set it, and the server warns when it does not.
  jwtSecret: process.env.JWT_SECRET ?? 'madar-food-development-secret',
  jwtExpiresIn: process.env.JWT_EXPIRES_IN ?? '7d',
  // Postgres. Empty means no database: the API runs on the in-memory seed, which
  // is how the tests run. Production sets it and the store is hydrated from it.
  databaseUrl: process.env.DATABASE_URL ?? '',
  // The platform owner. One account, held in the environment: no users row and
  // no registration route. ADMIN_PASSWORD_HASH is a bcrypt hash, never a plain
  // password, and the login route refuses every attempt until it is set.
  adminEmail: process.env.ADMIN_EMAIL ?? 'owner@madar.food',
  adminName: process.env.ADMIN_NAME ?? 'Madar Owner',
  adminPasswordHash: process.env.ADMIN_PASSWORD_HASH ?? '',
  // Web Push. The private key lives only in the environment; without both keys
  // the API still stores every notification and simply skips the push step.
  vapidPublicKey: process.env.VAPID_PUBLIC_KEY ?? '',
  vapidPrivateKey: process.env.VAPID_PRIVATE_KEY ?? '',
  vapidSubject: process.env.VAPID_SUBJECT ?? 'mailto:owner@madar.food',
  // The model that reads a photographed menu page. The key lives only here, in
  // the environment; the browser never sees it. Empty means menu reading is off
  // and the endpoint says so instead of returning a made-up reading.
  geminiApiKey: process.env.GEMINI_API_KEY ?? '',
  menuVisionModel: process.env.MENU_VISION_MODEL ?? 'gemini-2.5-flash',
});

module.exports = config;
