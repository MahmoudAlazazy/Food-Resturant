'use strict';

const service = require('../services/adminOrders.service');

module.exports = {
  list(req, res) { res.set('Cache-Control', 'no-store').json({ data: service.list(req.query) }); },
  byId(req, res) { res.set('Cache-Control', 'no-store').json({ data: service.byId(req.params.id) }); },
  stats(req, res) { res.set('Cache-Control', 'no-store').json({ data: service.stats(req.query) }); },
};
