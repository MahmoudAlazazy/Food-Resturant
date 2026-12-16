'use strict';

const ordersService = require('../services/orders.service');

const ordersController = {
  list(req, res) {
    res.json({ data: ordersService.list(req.userId, req.query) });
  },
  byId(req, res) {
    res.json({ data: ordersService.byId(req.userId, req.params.id) });
  },
  cart(req, res) {
    res.json({ data: ordersService.cart(req.userId) });
  },
  putCart(req, res) {
    res.json({ data: ordersService.setCart(req.userId, req.body.lines) });
  },
  setStatus(req, res) {
    res.json({
      data: ordersService.setStatus(req.params.id, req.body.status, req.restaurant?.restaurantId),
    });
  },
  cancel(req, res) {
    res.json({ data: ordersService.cancel(req.userId, req.params.id) });
  },
  place(req, res) {
    res.status(201).json({ data: ordersService.place(req.userId, req.body) });
  },
};

module.exports = ordersController;
