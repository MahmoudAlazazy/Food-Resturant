'use strict';

const { Router } = require('express');
const controller = require('../controllers/catalog.controller');
const validate = require('../middleware/validate');
const { listQuery } = require('../dtos/catalog.dto');

const router = Router();

router.get('/home', controller.home);
router.get('/categories', controller.categories);
router.get('/restaurants', validate(listQuery, 'query'), controller.restaurants);
router.get('/restaurants/:id', controller.restaurant);
router.get('/dishes', validate(listQuery, 'query'), controller.dishes);
router.get('/dishes/:id', controller.dish);
router.get('/offers', controller.offers);

module.exports = router;
