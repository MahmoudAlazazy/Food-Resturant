'use strict';

const ordersService = require('../services/orders.service');

const ordersController = {
  list(req, res) {
    res.json({ data: ordersService.list(req.query) });
  },
  byId(req, res) {
    res.json({ data: ordersService.byId(req.params.id) });
  },
  cart(req, res) {
    res.json({ data: ordersService.cart() });
  },
  putCart(req, res) {
    res.json({ data: ordersService.setCart(req.body.lines) });
  },
  place(req, res) {
    res.status(201).json({ data: ordersService.place(req.body) });
  },
};

module.exports = ordersController;
