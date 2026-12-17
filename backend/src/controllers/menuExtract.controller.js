'use strict';

const multer = require('multer');
const ApiError = require('../errors/ApiError');
const menuExtractService = require('../services/menuExtract.service');

/** Phone photos of a menu page; generous, but bounded. */
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 8 * 1024 * 1024, files: menuExtractService.MAX_PAGES },
});

/**
 * Reads photographed menu pages into a draft table. Nothing is written to the
 * catalogue here: the merchant corrects the draft and imports it separately.
 */
const menuExtractController = {
  receive(req, res, next) {
    upload.array('pages', menuExtractService.MAX_PAGES)(req, res, (error) => {
      if (error) {
        return next(
          ApiError.badRequest(
            error.code === 'LIMIT_FILE_SIZE' ? 'page_too_large' : 'upload_failed',
            error.code === 'LIMIT_FILE_SIZE'
              ? 'Each menu photo must be 8MB or smaller'
              : 'The menu photos could not be read',
          ),
        );
      }
      return next();
    });
  },

  async extract(req, res) {
    const data = await menuExtractService.extract({ files: req.files ?? [] });
    return res.status(200).json({ data });
  },
};

module.exports = menuExtractController;
