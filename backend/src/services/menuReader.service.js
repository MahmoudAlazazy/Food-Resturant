'use strict';

const ApiError = require('../errors/ApiError');

/**
 * Where a photographed menu page is read.
 *
 * This is the seam the rest of the importer talks to: one page in, one reading
 * out, in the shape the review table expects. The reader runs on our own server
 * and costs nothing per page, so it is not tied to any outside account.
 *
 * A reader module installed here must export:
 *   name                                  how it reads, shown in the draft
 *   async read({ bytes, mimeType })       -> { readable, unreadableReason, categories }
 *
 * Until one is installed the endpoint says so plainly, and the POS says the
 * reader is not available instead of showing invented rows.
 */

let installed = null;
try {
  // Installed by the server build. Kept optional so the API boots without it.
  // eslint-disable-next-line global-require, import/no-dynamic-require
  installed = require('./menuReader.local');
} catch (error) {
  installed = null;
}

const menuReader = {
  get available() {
    return Boolean(installed);
  },

  get name() {
    return installed?.name ?? 'none';
  },

  /** Test seam: run the endpoint against a reader without installing one. */
  with(reader) {
    return { name: reader.name ?? 'stub', read: reader.read ?? reader };
  },

  async read(page) {
    if (!installed) {
      throw new ApiError(
        503,
        'reader_not_available',
        'Menu reading is not available on this server yet',
      );
    }
    return installed.read(page);
  },
};

module.exports = menuReader;
