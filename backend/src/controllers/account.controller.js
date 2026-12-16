'use strict';

const accountService = require('../services/account.service');

const accountController = {
  profile(req, res) {
    res.json({ data: accountService.profile() });
  },
  updateProfile(req, res) {
    res.json({ data: accountService.updateProfile(req.body) });
  },
  addresses(req, res) {
    res.json({ data: accountService.addresses() });
  },
  paymentMethods(req, res) {
    res.json({ data: accountService.paymentMethods() });
  },
};

module.exports = accountController;
