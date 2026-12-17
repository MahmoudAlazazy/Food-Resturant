'use strict';

const db = require('./pool');
const migrate = require('./migrate');
const hydrate = require('./hydrate');
const persist = require('./persist');

/**
 * Brings the database up and the store in line with it.
 *
 * Returns `{ empty: true }` when the database holds no catalog yet, which is
 * the one case where boot has to write the seed in.
 */
async function start() {
  if (!db.enabled) {
    return { enabled: false, empty: false, applied: [], counts: {} };
  }
  const { applied } = await migrate();
  const result = await hydrate();
  return { enabled: true, applied, ...result };
}

async function stop() {
  try {
    await persist.flush();
  } finally {
    await db.close();
  }
}

module.exports = { start, stop, flush: persist.flush, enabled: db.enabled, query: db.query };
