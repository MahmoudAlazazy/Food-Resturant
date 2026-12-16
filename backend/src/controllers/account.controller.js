'use strict';

const accountService = require('../services/account.service');

const accountController = {
  profile(req, res) {
    res.json({ data: accountService.profile(req.userId) });
  },
  updateProfile(req, res) {
    res.json({ data: accountService.updateProfile(req.userId, req.body) });
  },
  addresses(req, res) {
    res.json({ data: accountService.addresses(req.userId) });
  },
  paymentMethods(req, res) {
    res.json({ data: accountService.paymentMethods(req.userId) });
  },
};

module.exports = accountController;
