'use strict';

const locationsAdminService = require('../services/locationsAdmin.service');

const locationsService = require('../services/locations.service');

const locationsAdminController = {
  tree(req, res) {
    res.json({ data: locationsService.tree() });
  },
  createGovernorate(req, res) {
    res.status(201).json({ data: locationsAdminService.createGovernorate(req.body) });
  },
  updateGovernorate(req, res) {
    res.json({ data: locationsAdminService.updateGovernorate(req.params.id, req.body) });
  },
  deleteGovernorate(req, res) {
    locationsAdminService.deleteGovernorate(req.params.id);
    res.status(204).end();
  },
  createCenter(req, res) {
    res.status(201).json({ data: locationsAdminService.createCenter(req.body) });
  },
  updateCenter(req, res) {
    res.json({ data: locationsAdminService.updateCenter(req.params.id, req.body) });
  },
  deleteCenter(req, res) {
    locationsAdminService.deleteCenter(req.params.id);
    res.status(204).end();
  },
};

module.exports = locationsAdminController;
