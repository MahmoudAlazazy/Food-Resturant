'use strict';

const { Router } = require('express');
const controller = require('../controllers/adminCatalog.controller');
const validate = require('../middleware/validate');
const adminAuth = require('../middleware/adminAuth');
const restaurantAuth = require('../middleware/restaurantAuth');
const dto = require('../dtos/adminCatalog.dto');
const locationsDto = require('../dtos/locationsAdmin.dto');
const locationsController = require('../controllers/locationsAdmin.controller');

const router = Router();

// Catalog writes need a signed-in restaurant account; the key still guards
// the location and offer admin routes until they move over too.
router.use(['/admin/dishes', '/admin/categories'], restaurantAuth);
router.use('/admin', adminAuth);

router.get('/admin/dishes', validate(dto.adminListQuery, 'query'), controller.dishes);
router.post('/admin/dishes', validate(dto.createDish), controller.createDish);
router.patch('/admin/dishes/:id', validate(dto.updateDish), controller.updateDish);
router.delete('/admin/dishes/:id', controller.deleteDish);

router.get('/admin/categories', validate(dto.adminListQuery, 'query'), controller.categories);
router.post('/admin/categories', validate(dto.createCategory), controller.createCategory);
router.patch('/admin/categories/:id', validate(dto.updateCategory), controller.updateCategory);
router.delete('/admin/categories/:id', controller.deleteCategory);

router.get('/admin/restaurants', validate(dto.adminListQuery, 'query'), controller.restaurants);
router.post('/admin/restaurants', validate(dto.createRestaurant), controller.createRestaurant);
router.patch('/admin/restaurants/:id', validate(dto.updateRestaurant), controller.updateRestaurant);
router.delete('/admin/restaurants/:id', controller.deleteRestaurant);

router.get('/admin/offers', validate(dto.adminListQuery, 'query'), controller.offers);
router.post('/admin/offers', validate(dto.createOffer), controller.createOffer);
router.patch('/admin/offers/:id', validate(dto.updateOffer), controller.updateOffer);
router.delete('/admin/offers/:id', controller.deleteOffer);

router.get('/admin/governorates', locationsController.tree);
router.post('/admin/governorates', validate(locationsDto.createGovernorate), locationsController.createGovernorate);
router.patch('/admin/governorates/:id', validate(locationsDto.updateGovernorate), locationsController.updateGovernorate);
router.delete('/admin/governorates/:id', locationsController.deleteGovernorate);

router.post('/admin/centers', validate(locationsDto.createCenter), locationsController.createCenter);
router.patch('/admin/centers/:id', validate(locationsDto.updateCenter), locationsController.updateCenter);
router.delete('/admin/centers/:id', locationsController.deleteCenter);

module.exports = router;
