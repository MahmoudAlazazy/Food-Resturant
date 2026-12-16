'use strict';

const { Router } = require('express');
const controller = require('../controllers/orders.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const { placeOrder, cart, ordersQuery } = require('../dtos/orders.dto');

const router = Router();

router.get('/me/orders', authenticate, validate(ordersQuery, 'query'), controller.list);
router.get('/orders/:id', authenticate, controller.byId);
router.post('/orders', authenticate, validate(placeOrder), controller.place);
router.get('/me/cart', authenticate, controller.cart);
router.put('/me/cart', authenticate, validate(cart), controller.putCart);

module.exports = router;
