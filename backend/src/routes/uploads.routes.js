'use strict';

const { Router } = require('express');
const controller = require('../controllers/uploads.controller');
const asyncHandler = require('../middleware/asyncHandler');

/**
 * Serving a photo is public: the app shows the same URL it was given at upload
 * time, and the POS shows it inside a menu.
 */
const router = Router();

router.get('/uploads/:file', asyncHandler(controller.show));

module.exports = router;
