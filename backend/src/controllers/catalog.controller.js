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
  cuisines(req, res) {
    res.json({ data: catalogService.cuisines() });
  },
  restaurants(req, res) {
    const { data, meta } = catalogService.restaurants(req.query);
    res.json({ data, meta });
  },
  restaurant(req, res) {
    res.json({ data: catalogService.restaurant(req.params.id) });
  },
  dishes(req, res) {
    const { data, meta } = catalogService.dishes(req.query);
    res.json({ data, meta });
  },
  popularDishes(req, res) {
    res.json(catalogService.popularDishes(req.query));
  },
  dish(req, res) {
    res.json({ data: catalogService.dish(req.params.id) });
  },
  offers(req, res) {
    res.json({ data: catalogService.offers(req.query) });
  },
};

module.exports = catalogController;
