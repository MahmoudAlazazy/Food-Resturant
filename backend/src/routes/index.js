'use strict';

const { Router } = require('express');
const authRoutes = require('./auth.routes');
const userRoutes = require('./user.routes');
const restaurantRoutes = require('./restaurant.routes');
const uploadsRoutes = require('./uploads.routes');
const adminRoutes = require('./admin.routes');

/**
 * Three surfaces, one per user type, plus the public photo URL:
 *
 *   /api/auth        signing in and the signed-in shopper's profile
 *   /api/user        what the customer does
 *   /api/restaurant  what the merchant does, scoped to its own restaurant
 *   /api/admin       the platform owner: stats and, later, moderation
 *   /api/uploads     serving a product photo (public, the URL is stored in menus)
 */
const router = Router();

router.use('/auth', authRoutes);
router.use('/user', userRoutes);
router.use('/restaurant', restaurantRoutes);
router.use('/admin', adminRoutes);
router.use(uploadsRoutes);

module.exports = router;
