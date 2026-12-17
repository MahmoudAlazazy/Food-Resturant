'use strict';

const service = require('../services/restaurantOrders.service');

/** A restaurant account only ever sees the orders of the restaurant it owns. */
const scoped = (req) => ({ ...req.query, restaurantId: req.restaurant?.restaurantId || req.query.restaurantId });

module.exports = {
  list(req, res) { res.set('Cache-Control', 'no-store').json({ data: service.list(scoped(req)) }); },
  byId(req, res) {
    res.set('Cache-Control', 'no-store').json({ data: service.byId(req.params.id, req.restaurant?.restaurantId) });
  },
  stats(req, res) { res.set('Cache-Control', 'no-store').json({ data: service.stats(scoped(req)) }); },
};
