'use strict';

const { Router } = require('express');
const controller = require('../controllers/account.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const { profile, address, paymentMethod } = require('../dtos/account.dto');

const router = Router();

router.use('/me', authenticate);

router.get('/me', controller.profile);
router.patch('/me', validate(profile), controller.updateProfile);
router.get('/me/addresses', controller.addresses);
router.get('/me/payment-methods', controller.paymentMethods);
router.post('/me/addresses', validate(address), controller.addAddress);
router.post('/me/payment-methods', validate(paymentMethod), controller.addPaymentMethod);

module.exports = router;
