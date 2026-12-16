'use strict';

const { Router } = require('express');
const controller = require('../controllers/account.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const { profile, address, addressPatch, paymentMethod, paymentMethodPatch } = require('../dtos/account.dto');

const router = Router();

router.use('/me', authenticate);

router.get('/me', controller.profile);
router.patch('/me', validate(profile), controller.updateProfile);
router.get('/me/addresses', controller.addresses);
router.get('/me/payment-methods', controller.paymentMethods);
router.post('/me/addresses', validate(address), controller.addAddress);
router.patch('/me/addresses/:id', validate(addressPatch), controller.updateAddress);
router.delete('/me/addresses/:id', controller.deleteAddress);
router.post('/me/payment-methods', validate(paymentMethod), controller.addPaymentMethod);
router.patch('/me/payment-methods/:id', validate(paymentMethodPatch), controller.updatePaymentMethod);
router.delete('/me/payment-methods/:id', controller.deletePaymentMethod);

module.exports = router;
