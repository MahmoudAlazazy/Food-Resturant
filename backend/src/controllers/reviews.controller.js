'use strict';

const reviewsService = require('../services/reviews.service');

/** Request in, service call out. */
const reviewsController = {
  list(req, res) {
    res.json({ data: reviewsService.list(req.params.id) });
  },
  create(req, res) {
    res.status(201).json({ data: reviewsService.create(req.userId, req.params.id, req.body) });
  },
};

module.exports = reviewsController;
