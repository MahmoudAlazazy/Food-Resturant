'use strict';

const pagesRepository = require('../repositories/pages.repository');
const { DEFAULTS } = require('../seed/pages');
const ApiError = require('../errors/ApiError');

const pagesService = {
  /** The public read: only a published page exists as far as the app knows. */
  published(slug) {
    const page = pagesRepository.bySlug(slug);
    if (!page || page.published === false) {
      throw ApiError.notFound('page_not_found', `No published page with slug ${slug}`);
    }
    return {
      slug: page.slug,
      title: page.title,
      body: page.body,
      updatedAt: page.updatedAt,
    };
  },

  /** Everything, published or not, for the owner's editor. */
  list() {
    return pagesRepository
      .all()
      .map((page) => ({
        slug: page.slug,
        title: page.title,
        body: page.body,
        published: page.published !== false,
        updatedAt: page.updatedAt,
        updatedBy: page.updatedBy ?? 'owner',
      }))
      .sort((a, b) => a.slug.localeCompare(b.slug));
  },

  bySlug(slug) {
    const page = pagesRepository.bySlug(slug);
    if (!page) {
      throw ApiError.notFound('page_not_found', `No page with slug ${slug}`);
    }
    return {
      slug: page.slug,
      title: page.title,
      body: page.body,
      published: page.published !== false,
      updatedAt: page.updatedAt,
      updatedBy: page.updatedBy ?? 'owner',
    };
  },

  /** The owner rewrites a page. The body is stored exactly as it was typed. */
  update(slug, { title, body, published }) {
    const existing = pagesRepository.bySlug(slug);
    if (!existing) {
      throw ApiError.notFound('page_not_found', `No page with slug ${slug}`);
    }
    const updated = {
      ...existing,
      title: title ?? existing.title,
      body: body ?? existing.body,
      published: published === undefined ? existing.published !== false : published,
      updatedAt: new Date().toISOString(),
      updatedBy: 'owner',
    };
    pagesRepository.upsert(updated);
    return this.bySlug(slug);
  },
};

module.exports = { pagesService, DEFAULTS };
