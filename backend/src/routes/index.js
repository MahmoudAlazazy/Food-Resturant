'use strict';

const { Router } = require('express');
const catalogRoutes = require('./catalog.routes');
const ordersRoutes = require('./orders.routes');
const accountRoutes = require('./account.routes');
const authRoutes = require('./auth.routes');
const locationsRoutes = require('./locations.routes');
const adminCatalogRoutes = require('./adminCatalog.routes');
const restaurantAuthRoutes = require('./restaurantAuth.routes');
const uploadsRoutes = require('./uploads.routes');
const seedRoutes = require('./seed.routes');

const router = Router();

router.use(catalogRoutes);
router.use(ordersRoutes);
router.use(accountRoutes);
router.use(authRoutes);
router.use(locationsRoutes);
router.use(adminCatalogRoutes);
router.use(restaurantAuthRoutes);
router.use(uploadsRoutes);
router.use(seedRoutes);

module.exports = router;
