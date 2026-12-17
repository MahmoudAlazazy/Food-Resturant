'use strict';

const adminService = require('../services/admin.service');

const adminController = {
  login(req, res) {
    res.json({ data: adminService.login(req.body) });
  },
  stats(req, res) {
    res.json({ data: adminService.stats() });
  },
  merchants(req, res) {
    res.json(adminService.merchants(req.query));
  },
  setMerchantStatus(req, res) {
    res.json({ data: adminService.setMerchantStatus(req.params.id, req.body.status) });
  },
  customers(req, res) {
    res.json(adminService.customers(req.query));
  },
};

module.exports = adminController;
