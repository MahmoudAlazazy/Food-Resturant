'use strict';

const { Router } = require('express');
const controller = require('../controllers/restaurantAuth.controller');
const validate = require('../middleware/validate');
const restaurantAuth = require('../middleware/restaurantAuth');
const dto = require('../dtos/restaurantAuth.dto');

const router = Router();

// The shopper app already owns /auth/login and /auth/register, so the
// restaurant account lives under its own prefix.
router.post('/restaurant/auth/register', validate(dto.register), controller.register);
router.post('/restaurant/auth/login', validate(dto.login), controller.login);
router.get('/restaurant/auth/me', restaurantAuth, controller.me);

module.exports = router;
