'use strict';

const { Router } = require('express');
const controller = require('../controllers/locations.controller');

const router = Router();

router.get('/locations', controller.tree);

module.exports = router;
