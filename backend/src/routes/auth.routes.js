'use strict';

const { Router } = require('express');
const controller = require('../controllers/auth.controller');
const accountController = require('../controllers/account.controller');
const validate = require('../middleware/validate');
const authenticate = require('../middleware/authenticate');
const dto = require('../dtos/auth.dto');
const accountDto = require('../dtos/account.dto');

/** Signing in, signing up, and the profile of the signed-in shopper. */
const router = Router();

router.post('/register', validate(dto.register), controller.register);
router.post('/login', validate(dto.login), controller.login);
router.post('/forgot-password', validate(dto.emailOnly), controller.forgotPassword);
router.post('/verify-code', validate(dto.code), controller.verifyCode);
router.post('/reset-password', validate(dto.resetPassword), controller.resetPassword);

router.get('/me', authenticate, accountController.profile);
router.patch('/me', authenticate, validate(accountDto.profile), accountController.updateProfile);

module.exports = router;
