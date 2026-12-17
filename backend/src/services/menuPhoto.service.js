'use strict';

const sharp = require('sharp');
const config = require('../config');
const ApiError = require('../errors/ApiError');
const { boxToPixels } = require('../domain/crop');
const { nextUploadId } = require('../domain/media');
const uploadsRepository = require('../repositories/uploads.repository');
const persist = require('../db/persist');

/** The longest side a stored dish photo keeps. Cards never need more. */
const MAX_SIDE = 1024;
/** A phone photo of a menu page is a lot of pixels; refuse anything absurd. */
const MAX_INPUT_PIXELS = 40 * 1000 * 1000;

/**
 * Cuts one dish's picture out of a menu page that the merchant already
 * uploaded, stores it as an ordinary upload, and hands back the URL the app and
 * the POS both read.
 *
 * The page itself is never modified and the crop is a real stored image, so a
 * dish imported this way is indistinguishable from one whose photo the merchant
 * uploaded by hand.
 */
const menuPhotoService = {
  async crop({ uploadId, box }) {
    const page = await uploadsRepository.byId(uploadId);
    if (!page) {
      throw ApiError.notFound('upload_not_found', `No upload with id ${uploadId}`);
    }

    let normalized;
    try {
      // rotate() applies the camera's orientation flag, so a page shot sideways
      // is measured in the same orientation the detector saw.
      normalized = await sharp(page.body, { limitInputPixels: MAX_INPUT_PIXELS })
        .rotate()
        .toBuffer({ resolveWithObject: true });
    } catch (error) {
      throw ApiError.badRequest('upload_not_image', 'That upload is not an image that can be cropped');
    }

    const { width, height } = normalized.info;
    const fit = boxToPixels(box, { width, height });
    if (!fit.ok) {
      const message =
        fit.reason === 'too_small'
          ? 'The detected region is too small to use as a dish photo'
          : fit.reason === 'aspect'
            ? 'The detected region is a line of text, not a picture'
            : 'The detected region is not on the page';
      throw ApiError.badRequest(`crop_${fit.reason}`, message);
    }

    const body = await sharp(normalized.data, { limitInputPixels: MAX_INPUT_PIXELS })
      .extract(fit.rect)
      .resize({
        width: Math.min(fit.rect.width, MAX_SIDE),
        height: Math.min(fit.rect.height, MAX_SIDE),
        fit: 'inside',
        withoutEnlargement: true,
      })
      .jpeg({ quality: 86, chromaSubsampling: '4:4:4' })
      .toBuffer({ resolveWithObject: true });

    const id = nextUploadId();
    const name = `${id}.jpg`;
    const stored = { body: body.data, type: 'image/jpeg', name };
    uploadsRepository.insert(id, stored);
    persist.saveUpload(id, stored);

    return {
      id,
      url: `${config.publicBaseUrl}${config.apiPrefix}/uploads/${name}`,
      name,
      bytes: body.data.length,
      width: body.info.width,
      height: body.info.height,
      source: { uploadId, box },
    };
  },
};

module.exports = menuPhotoService;
