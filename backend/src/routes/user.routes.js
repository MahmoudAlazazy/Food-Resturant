'use strict';

const { Router } = require('express');
const catalogController = require('../controllers/catalog.controller');
const ordersController = require('../controllers/orders.controller');
const accountController = require('../controllers/account.controller');
const locationsController = require('../controllers/locations.controller');
const reviewsController = require('../controllers/reviews.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const { listQuery } = require('../dtos/catalog.dto');
const { placeOrder, cart, ordersQuery } = require('../dtos/orders.dto');
const { profile, address, addressPatch, paymentMethod, paymentMethodPatch } = require('../dtos/account.dto');
const { createReview } = require('../dtos/reviews.dto');

/**
 * Everything the shopper does. Browsing is open; the cart, the orders, the
 * addresses and the cards belong to the signed-in account.
 */
const router = Router();

router.get('/home', catalogController.home);
router.get('/categories', catalogController.categories);
router.get('/restaurants', validate(listQuery, 'query'), catalogController.restaurants);
router.get('/restaurants/:id', catalogController.restaurant);
router.get('/dishes', validate(listQuery, 'query'), catalogController.dishes);
router.get('/dishes/popular', validate(listQuery, 'query'), catalogController.popularDishes);
router.get('/dishes/:id', catalogController.dish);
router.get('/offers', catalogController.offers);
router.get('/locations', locationsController.tree);
router.get('/restaurants/:id/reviews', reviewsController.list);

router.use(authenticate);

router.post('/restaurants/:id/reviews', validate(createReview), reviewsController.create);

router.get('/cart', ordersController.cart);
router.put('/cart', validate(cart), ordersController.putCart);

router.get('/orders', validate(ordersQuery, 'query'), ordersController.list);
router.post('/orders', validate(placeOrder), ordersController.place);
router.get('/orders/:id', ordersController.byId);
router.post('/orders/:id/cancel', ordersController.cancel);

router.get('/addresses', accountController.addresses);
router.post('/addresses', validate(address), accountController.addAddress);
router.patch('/addresses/:id', validate(addressPatch), accountController.updateAddress);
router.delete('/addresses/:id', accountController.deleteAddress);

router.get('/payment-methods', accountController.paymentMethods);
router.post('/payment-methods', validate(paymentMethod), accountController.addPaymentMethod);
router.patch('/payment-methods/:id', validate(paymentMethodPatch), accountController.updatePaymentMethod);
router.delete('/payment-methods/:id', accountController.deletePaymentMethod);

module.exports = router;
