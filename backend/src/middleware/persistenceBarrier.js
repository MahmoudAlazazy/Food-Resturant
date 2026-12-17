'use strict';

const persist = require('../db/persist');

/**
 * A write is only answered once it has reached Postgres.
 *
 * Every mutation queues its SQL (see `db/persist.js`); this middleware holds the
 * response body back until that queue is empty, so a 2xx means the change is
 * committed. If the database refused the write, the caller gets a 503 instead
 * of a success it would later find missing.
 */
function persistenceBarrier(req, res, next) {
  if (req.method === 'GET' || req.method === 'HEAD' || req.method === 'OPTIONS') {
    return next();
  }
  const send = res.json.bind(res);
  res.json = (body) => {
    persist
      .flush()
      .then(() => send(body))
      .catch(() => {
        if (res.headersSent) return;
        res.status(503);
        send({
          error: {
            code: 'storage_unavailable',
            message: 'The change could not be saved',
            details: [],
          },
        });
      });
    return res;
  };
  return next();
}

module.exports = persistenceBarrier;
