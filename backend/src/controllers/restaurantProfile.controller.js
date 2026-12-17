'use strict';

const restaurantAuthService = require('../services/restaurantAuth.service');

/** The signed-in merchant's own account and shop. */
const restaurantProfileController = {
  show(req, res) {
    res.json({ data: restaurantAuthService.profile(req.restaurant.id) });
  },
  update(req, res) {
    res.json({ data: restaurantAuthService.updateProfile(req.restaurant.id, req.body) });
  },
};

module.exports = restaurantProfileController;
