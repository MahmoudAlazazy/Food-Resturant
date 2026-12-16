'use strict';

const catalogService = require('../services/catalog.service');

/** Request in, service call out. No rules here. */
const catalogController = {
  categories(req, res) {
    res.json({ data: catalogService.categories() });
  },
  home(req, res) {
    res.json({ data: catalogService.home(req.query) });
  },
  restaurants(req, res) {
    res.json({ data: catalogService.restaurants(req.query) });
  },
  restaurant(req, res) {
    res.json({ data: catalogService.restaurant(req.params.id) });
  },
  dishes(req, res) {
    res.json({ data: catalogService.dishes(req.query) });
  },
  dish(req, res) {
    res.json({ data: catalogService.dish(req.params.id) });
  },
  offers(req, res) {
    res.json({ data: catalogService.offers(req.query) });
  },
};

module.exports = catalogController;
