'use strict';

const { Router } = require('express');
const restaurantAuth = require('../middleware/restaurantAuth');
const validate = require('../middleware/validate');

const authController = require('../controllers/restaurantAuth.controller');
const authDto = require('../dtos/restaurantAuth.dto');
const profileController = require('../controllers/restaurantProfile.controller');
const profileDto = require('../dtos/restaurantProfile.dto');
const catalogController = require('../controllers/restaurantCatalog.controller');
const catalogDto = require('../dtos/restaurantCatalog.dto');
const menuImportDto = require('../dtos/menuImport.dto');
const ordersController = require('../controllers/orders.controller');
const restaurantOrdersController = require('../controllers/restaurantOrders.controller');
const ordersDto = require('../dtos/orders.dto');
const restaurantOrdersDto = require('../dtos/restaurantOrders.dto');
const uploadsController = require('../controllers/uploads.controller');
const menuPhotoController = require('../controllers/menuPhoto.controller');
const menuPhotoDto = require('../dtos/menuPhoto.dto');
const menuExtractController = require('../controllers/menuExtract.controller');
const asyncHandler = require('../middleware/asyncHandler');

/**
 * Everything the merchant does, and only inside its own restaurant: the
 * controllers scope every read and write to `req.restaurant`.
 */
const notifications = require('../controllers/notifications.controller');

const router = Router();

// Signing in, and opening the account, happen before there is a session.
router.post('/auth/register', validate(authDto.register), authController.register);
router.post('/auth/login', validate(authDto.login), authController.login);

// The push public key is not a secret: a browser needs it to subscribe.
router.get('/push/public-key', notifications.merchant.publicKey);

router.use(restaurantAuth);

router.get('/auth/me', authController.me);
router.get('/profile', profileController.show);
router.patch('/profile', validate(profileDto.update), profileController.update);

// The paper-menu importer writes a whole menu in one call.
router.post('/menu/import', validate(menuImportDto.importMenu), catalogController.importMenu);

// One dish photo cut out of a menu page the merchant uploaded. The page is left
// as it is; the crop is stored as its own upload and becomes the dish image.
router.post('/menu/photo', validate(menuPhotoDto.cropRegion), asyncHandler(menuPhotoController.crop));

// Reads photographed menu pages into a draft the merchant corrects. Writes
// nothing: the catalogue only changes through POST /menu/import.
router.post(
  '/menu/extract',
  menuExtractController.receive,
  asyncHandler(menuExtractController.extract),
);

router.get('/categories', validate(catalogDto.restaurantListQuery, 'query'), catalogController.categories);
router.post('/categories', validate(catalogDto.createCategory), catalogController.createCategory);
router.patch('/categories/:id', validate(catalogDto.updateCategory), catalogController.updateCategory);
router.delete('/categories/:id', catalogController.deleteCategory);

router.get('/products', validate(catalogDto.restaurantListQuery, 'query'), catalogController.dishes);
router.post('/products', validate(catalogDto.createDish), catalogController.createDish);
router.patch('/products/:id', validate(catalogDto.updateDish), catalogController.updateDish);
router.delete('/products/:id', catalogController.deleteDish);

router.get('/orders', validate(restaurantOrdersDto.restaurantOrdersQuery, 'query'), restaurantOrdersController.list);
router.get('/orders/:id', restaurantOrdersController.byId);
router.patch('/orders/:id/status', validate(ordersDto.orderStatus), ordersController.setStatus);
router.get('/stats', validate(restaurantOrdersDto.restaurantStatsQuery, 'query'), restaurantOrdersController.stats);

router.post('/uploads', uploadsController.create);

/** The merchant's own bell, the same shape as the customer's. */
router.get('/notifications', notifications.merchant.list);
router.post('/notifications/read-all', notifications.merchant.markAllRead);
router.post('/notifications/:id/read', notifications.merchant.markRead);
router.post('/push/subscriptions', notifications.merchant.subscribe);
router.delete('/push/subscriptions', notifications.merchant.unsubscribe);

module.exports = router;
