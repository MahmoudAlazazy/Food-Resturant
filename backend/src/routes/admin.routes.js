'use strict';

const { Router } = require('express');
const controller = require('../controllers/admin.controller');
const adminAuth = require('../middleware/adminAuth');
const validate = require('../middleware/validate');
const dto = require('../dtos/admin.dto');
const notifications = require('../controllers/notifications.controller');

/**
 * The platform owner's surface. Signing in is the only open route; every other
 * route needs the owner's token.
 */
const router = Router();

router.post('/auth/login', validate(dto.login), controller.login);
router.get('/stats', adminAuth, controller.stats);
router.get('/merchants', adminAuth, validate(dto.merchantsQuery, 'query'), controller.merchants);
router.patch(
  '/merchants/:id',
  adminAuth,
  validate(dto.merchantStatus),
  controller.setMerchantStatus,
);
router.get('/customers', adminAuth, validate(dto.customersQuery, 'query'), controller.customers);
router.post('/messages', adminAuth, validate(dto.message), notifications.send);
router.get('/push/status', adminAuth, notifications.pushStatus);

module.exports = router;
