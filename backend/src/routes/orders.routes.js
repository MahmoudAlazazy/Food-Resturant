'use strict';

const { Router } = require('express');
const controller = require('../controllers/orders.controller');
const validate = require('../middleware/validate');
const { placeOrder, cart, ordersQuery } = require('../dtos/orders.dto');

const router = Router();

router.get('/me/orders', validate(ordersQuery, 'query'), controller.list);
router.get('/orders/:id', controller.byId);
router.post('/orders', validate(placeOrder), controller.place);
router.get('/me/cart', controller.cart);
router.put('/me/cart', validate(cart), controller.putCart);

module.exports = router;
