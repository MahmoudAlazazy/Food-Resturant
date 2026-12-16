'use strict';

const locationsService = require('../services/locations.service');

const locationsController = {
  tree(req, res) {
    res.json({ data: locationsService.tree() });
  },
};

module.exports = locationsController;
