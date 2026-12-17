'use strict';

const restaurantCatalogService = require('../services/restaurantCatalog.service');

/** Request in, service call out. No rules here. */
const restaurantCatalogController = {
  dishes(req, res) {
    // A restaurant account only ever sees the dishes of the restaurant it owns.
    const owned = req.restaurant?.restaurantId;
    res.json({
      data: restaurantCatalogService.dishes({ ...req.query, restaurantId: owned || req.query.restaurantId }),
    });
  },
  importMenu(req, res) {
    res.status(201).json({ data: restaurantCatalogService.importMenu(req.body, req.restaurant) });
  },
  createDish(req, res) {
    res.status(201).json({ data: restaurantCatalogService.createDish(req.body, req.restaurant) });
  },
  updateDish(req, res) {
    res.json({ data: restaurantCatalogService.updateDish(req.params.id, req.body, req.restaurant) });
  },
  deleteDish(req, res) {
    restaurantCatalogService.deleteDish(req.params.id, req.restaurant);
    res.status(204).send();
  },

  categories(req, res) {
    const owned = req.restaurant?.restaurantId;
    res.json({
      data: restaurantCatalogService.categories({ ...req.query, restaurantId: owned || req.query.restaurantId }),
    });
  },
  createCategory(req, res) {
    res.status(201).json({ data: restaurantCatalogService.createCategory(req.body, req.restaurant) });
  },
  updateCategory(req, res) {
    res.json({ data: restaurantCatalogService.updateCategory(req.params.id, req.body, req.restaurant) });
  },
  deleteCategory(req, res) {
    restaurantCatalogService.deleteCategory(req.params.id, req.restaurant);
    res.status(204).send();
  },

  restaurants(req, res) {
    res.json({ data: restaurantCatalogService.restaurants(req.query) });
  },
  createRestaurant(req, res) {
    res.status(201).json({ data: restaurantCatalogService.createRestaurant(req.body) });
  },
  updateRestaurant(req, res) {
    res.json({ data: restaurantCatalogService.updateRestaurant(req.params.id, req.body) });
  },
  deleteRestaurant(req, res) {
    restaurantCatalogService.deleteRestaurant(req.params.id);
    res.status(204).send();
  },

  offers(req, res) {
    res.json({ data: restaurantCatalogService.offers(req.query) });
  },
  createOffer(req, res) {
    res.status(201).json({ data: restaurantCatalogService.createOffer(req.body) });
  },
  updateOffer(req, res) {
    res.json({ data: restaurantCatalogService.updateOffer(req.params.id, req.body) });
  },
  deleteOffer(req, res) {
    restaurantCatalogService.deleteOffer(req.params.id);
    res.status(204).send();
  },
};

module.exports = restaurantCatalogController;
