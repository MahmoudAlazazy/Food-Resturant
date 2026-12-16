'use strict';

const adminCatalogService = require('../services/adminCatalog.service');

/** Request in, service call out. No rules here. */
const adminCatalogController = {
  dishes(req, res) {
    // A restaurant account only ever sees the dishes of the restaurant it owns.
    const owned = req.restaurant?.restaurantId;
    res.json({
      data: adminCatalogService.dishes({ ...req.query, restaurantId: owned || req.query.restaurantId }),
    });
  },
  createDish(req, res) {
    res.status(201).json({ data: adminCatalogService.createDish(req.body, req.restaurant) });
  },
  updateDish(req, res) {
    res.json({ data: adminCatalogService.updateDish(req.params.id, req.body, req.restaurant) });
  },
  deleteDish(req, res) {
    adminCatalogService.deleteDish(req.params.id, req.restaurant);
    res.status(204).send();
  },

  categories(req, res) {
    const owned = req.restaurant?.restaurantId;
    res.json({
      data: adminCatalogService.categories({ ...req.query, restaurantId: owned || req.query.restaurantId }),
    });
  },
  createCategory(req, res) {
    res.status(201).json({ data: adminCatalogService.createCategory(req.body, req.restaurant) });
  },
  updateCategory(req, res) {
    res.json({ data: adminCatalogService.updateCategory(req.params.id, req.body, req.restaurant) });
  },
  deleteCategory(req, res) {
    adminCatalogService.deleteCategory(req.params.id, req.restaurant);
    res.status(204).send();
  },

  restaurants(req, res) {
    res.json({ data: adminCatalogService.restaurants(req.query) });
  },
  createRestaurant(req, res) {
    res.status(201).json({ data: adminCatalogService.createRestaurant(req.body) });
  },
  updateRestaurant(req, res) {
    res.json({ data: adminCatalogService.updateRestaurant(req.params.id, req.body) });
  },
  deleteRestaurant(req, res) {
    adminCatalogService.deleteRestaurant(req.params.id);
    res.status(204).send();
  },

  offers(req, res) {
    res.json({ data: adminCatalogService.offers(req.query) });
  },
  createOffer(req, res) {
    res.status(201).json({ data: adminCatalogService.createOffer(req.body) });
  },
  updateOffer(req, res) {
    res.json({ data: adminCatalogService.updateOffer(req.params.id, req.body) });
  },
  deleteOffer(req, res) {
    adminCatalogService.deleteOffer(req.params.id);
    res.status(204).send();
  },
};

module.exports = adminCatalogController;
