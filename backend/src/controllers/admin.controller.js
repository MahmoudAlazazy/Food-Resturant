'use strict';

const adminService = require('../services/admin.service');

const adminController = {
  login(req, res) {
    res.json({ data: adminService.login(req.body) });
  },
  stats(req, res) {
    res.json({ data: adminService.stats() });
  },
};

module.exports = adminController;
