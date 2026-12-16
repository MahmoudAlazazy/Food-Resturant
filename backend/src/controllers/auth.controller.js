'use strict';

const authService = require('../services/auth.service');

const authController = {
  login(req, res) {
    res.json({ data: authService.login(req.body) });
  },
  register(req, res) {
    res.status(201).json({ data: authService.register(req.body) });
  },
  forgotPassword(req, res) {
    res.json({ data: authService.requestReset(req.body) });
  },
  verifyCode(req, res) {
    res.json({ data: authService.verifyCode(req.body) });
  },
  resetPassword(req, res) {
    res.json({ data: authService.resetPassword(req.body) });
  },
};

module.exports = authController;
