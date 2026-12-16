'use strict';

const restaurantAuthService = require('../services/restaurantAuth.service');

const restaurantAuthController = {
  register(req, res) {
    res.status(201).json({ data: restaurantAuthService.register(req.body) });
  },
  login(req, res) {
    res.json({ data: restaurantAuthService.login(req.body) });
  },
  me(req, res) {
    res.json({ data: restaurantAuthService.me(req.restaurant.id) });
  },
};

module.exports = restaurantAuthController;
