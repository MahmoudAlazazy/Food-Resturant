'use strict';

const { Router } = require('express');
const controller = require('../controllers/auth.controller');
const validate = require('../middleware/validate');
const dto = require('../dtos/auth.dto');

const router = Router();

router.post('/auth/login', validate(dto.login), controller.login);
router.post('/auth/register', validate(dto.register), controller.register);
router.post('/auth/forgot-password', validate(dto.emailOnly), controller.forgotPassword);
router.post('/auth/verify-code', validate(dto.code), controller.verifyCode);
router.post('/auth/reset-password', validate(dto.resetPassword), controller.resetPassword);

module.exports = router;
