'use strict';

const menuPhotoService = require('../services/menuPhoto.service');

/**
 * The photo half of the menu importer: a region of an uploaded menu page becomes
 * a stored dish photo. The router puts this behind the merchant session, so the
 * caller is always a signed-in merchant.
 */
const menuPhotoController = {
  async crop(req, res) {
    const data = await menuPhotoService.crop(req.body);
    return res.status(201).json({ data });
  },
};

module.exports = menuPhotoController;
