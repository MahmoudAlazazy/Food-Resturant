'use strict';

const config = require('../config');

/**
 * One rule for every image the API hands out: the URL must resolve from the
 * public origin.
 *
 * Rows written by an older seed, or by a developer running the API locally
 * against a shared database, can carry http://localhost:8080 in the stored
 * value. The app cannot load those, so it draws a placeholder - which is how a
 * screen of drinks ends up as grey tiles. Every payload is normalised here
 * instead of trusting what is in the row.
 */
function publicUrl(url) {
  if (typeof url !== 'string' || url.trim() === '') return url ?? null;
  const value = url.trim();
  const base = config.publicBaseUrl;

  if (value.startsWith('/')) return `${base}${value}`;

  let parsed;
  try {
    parsed = new URL(value);
  } catch (error) {
    return `${base}/${value.replace(/^\/+/, '')}`;
  }
  const local = ['localhost', '127.0.0.1', '0.0.0.0', '::1'].includes(parsed.hostname);
  if (local) return `${base}${parsed.pathname}${parsed.search}`;
  return value;
}

/**
 * The id a stored image is addressed by. Unguessable and filesystem safe, so the
 * same rule serves a merchant's upload and a photo cropped out of a menu page.
 */
function nextUploadId() {
  return `u-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
}

module.exports = { publicUrl, nextUploadId };
