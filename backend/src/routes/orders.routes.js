'use strict';

const { Router } = require('express');
const controller = require('../controllers/orders.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const adminAuth = require('../middleware/adminAuth');
const { placeOrder, cart, ordersQuery, orderStatus } = require('../dtos/orders.dto');

const adminOrders = require('../controllers/adminOrders.controller');
const { adminOrdersQuery, adminStatsQuery } = require('../dtos/adminOrders.dto');

const router = Router();

router.get('/me/orders', authenticate, validate(ordersQuery, 'query'), controller.list);
router.get('/orders/:id', authenticate, controller.byId);
router.post('/orders/:id/cancel', authenticate, controller.cancel);
router.post('/orders', authenticate, validate(placeOrder), controller.place);
router.get('/me/cart', authenticate, controller.cart);
router.put('/me/cart', authenticate, validate(cart), controller.putCart);

router.get('/admin/orders', adminAuth, validate(adminOrdersQuery, 'query'), adminOrders.list);
router.get('/admin/orders/:id', adminAuth, adminOrders.byId);
router.get('/admin/stats', adminAuth, validate(adminStatsQuery, 'query'), adminOrders.stats);

// The kitchen moves an order along: preparing -> on_the_way -> delivered.
router.patch('/admin/orders/:id/status', adminAuth, validate(orderStatus), controller.setStatus);

module.exports = router;
