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
  addAddress(req, res) {
    res.status(201).json({ data: accountService.addAddress(req.userId, req.body) });
  },
  updateAddress(req, res) {
    res.json({ data: accountService.updateAddress(req.userId, req.params.id, req.body) });
  },
  deleteAddress(req, res) {
    accountService.deleteAddress(req.userId, req.params.id);
    res.status(204).end();
  },
  updatePaymentMethod(req, res) {
    res.json({ data: accountService.updatePaymentMethod(req.userId, req.params.id, req.body) });
  },
  deletePaymentMethod(req, res) {
    accountService.deletePaymentMethod(req.userId, req.params.id);
    res.status(204).end();
  },
  addPaymentMethod(req, res) {
    res.status(201).json({ data: accountService.addPaymentMethod(req.userId, req.body) });
  },
};

module.exports = accountController;
