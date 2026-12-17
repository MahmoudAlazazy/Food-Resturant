'use strict';

const { pagesService } = require('../services/pages.service');

const pagesController = {
  published(req, res) {
    res.json({ data: pagesService.published(req.params.slug) });
  },
  list(req, res) {
    res.json({ data: pagesService.list() });
  },
  bySlug(req, res) {
    res.json({ data: pagesService.bySlug(req.params.slug) });
  },
  update(req, res) {
    res.json({ data: pagesService.update(req.params.slug, req.body) });
  },
};

module.exports = pagesController;
