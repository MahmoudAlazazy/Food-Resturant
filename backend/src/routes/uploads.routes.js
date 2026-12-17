'use strict';

const { Router } = require('express');
const multer = require('multer');
const config = require('../config');
const uploadsRepository = require('../repositories/uploads.repository');
const persist = require('../db/persist');
const restaurantAuth = require('../middleware/restaurantAuth');
const asyncHandler = require('../middleware/asyncHandler');
const ApiError = require('../errors/ApiError');

const allowed = new Set(['image/jpeg', 'image/png', 'image/webp']);
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 1 },
});

const router = Router();

/** Product images, kept in the database so they survive a deploy. */
router.post('/uploads', restaurantAuth, (req, res, next) => {
  upload.single('file')(req, res, (error) => {
    if (error) {
      return next(
        ApiError.badRequest(
          error.code === 'LIMIT_FILE_SIZE' ? 'file_too_large' : 'upload_failed',
          error.code === 'LIMIT_FILE_SIZE'
            ? 'The image must be 5MB or smaller'
            : 'The image could not be read',
        ),
      );
    }
    const file = req.file;
    if (!file) {
      return next(ApiError.badRequest('file_missing', 'Send the image as the "file" field'));
    }
    if (!allowed.has(file.mimetype)) {
      return next(
        ApiError.badRequest('file_type', 'Use a JPG, PNG or WEBP image'),
      );
    }
    const id = `u-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
    const extension = file.mimetype === 'image/png' ? 'png' : file.mimetype === 'image/webp' ? 'webp' : 'jpg';
    const stored = { body: file.buffer, type: file.mimetype, name: `${id}.${extension}` };
    uploadsRepository.insert(id, stored);
    persist.saveUpload(id, stored);
    return res.status(201).json({
      data: {
        url: `${config.publicBaseUrl}${config.apiPrefix}/uploads/${id}.${extension}`,
        id,
        name: `${id}.${extension}`,
        bytes: file.size,
        type: file.mimetype,
      },
    });
  });
});

router.get(
  '/uploads/:file',
  asyncHandler(async (req, res) => {
    const id = String(req.params.file).split('.')[0];
    const stored = await uploadsRepository.byId(id);
    if (!stored) {
      return res.status(404).json({ error: { code: 'upload_not_found', message: 'No such upload' } });
    }
    res.set('Content-Type', stored.type);
    res.set('Cache-Control', 'public, max-age=86400');
    return res.send(stored.body);
  }),
);

module.exports = router;
