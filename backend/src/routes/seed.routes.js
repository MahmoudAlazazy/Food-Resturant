'use strict';

const { Router } = require('express');
const adminAuth = require('../middleware/adminAuth');
const merchantSeedService = require('../services/merchantSeed.service');

const router = Router();

/**
 * Rebuilds the four demo merchants. The boot seed uses the same service, so a
 * manual re-run and a restart can never produce different data.
 */
router.post('/admin/seed', adminAuth, (req, res) => {
  res.json({ data: merchantSeedService.seed() });
});

module.exports = router;
