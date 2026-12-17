'use strict';

const db = require('../db/pool');
const { store } = require('./store');

/**
 * Product photos. The bytes live in Postgres (`uploads.body`) because Render's
 * free filesystem is wiped on every deploy; the in-memory map stays as the hot
 * copy so a photo that was just uploaded is served without a round trip.
 */
const uploadsRepository = {
  insert(id, stored) {
    store.uploads[id] = stored;
    return stored;
  },
  /** The stored photo for an id, from memory first and then the database. */
  async byId(id) {
    const cached = store.uploads[id];
    if (cached) return cached;
    if (!db.enabled) return null;
    const { rows } = await db.query(
      'select name, mime_type, body from uploads where id = $1 limit 1',
      [id],
    );
    if (rows.length === 0) return null;
    const row = rows[0];
    const stored = { body: row.body, type: row.mime_type, name: row.name };
    store.uploads[id] = stored;
    return stored;
  },
};

module.exports = uploadsRepository;
