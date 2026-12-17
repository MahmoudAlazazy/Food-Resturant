'use strict';

const { store } = require('./store');
const persist = require('../db/persist');

/** The platform's own pages: privacy policy, terms, about, refunds. */
const pagesRepository = {
  all() {
    return store.pages;
  },
  bySlug(slug) {
    return store.pages.find((page) => page.slug === slug) ?? null;
  },
  upsert(page) {
    const exists = store.pages.some((row) => row.slug === page.slug);
    store.pages = exists
      ? store.pages.map((row) => (row.slug === page.slug ? page : row))
      : [...store.pages, page];
    persist.savePage(page);
    return page;
  },
};

module.exports = pagesRepository;
