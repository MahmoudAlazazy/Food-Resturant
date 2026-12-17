'use strict';

/**
 * Body of POST /restaurant/menu-import/crop.
 *
 * `box` is the region as a fraction of the page, which is what the detector
 * returns: it does not depend on the photo's resolution, so the same box works
 * whether the merchant shot the page with a phone or uploaded a scan.
 */
function cropRegion(body) {
  const errors = [];
  const value = {};

  if (typeof body.uploadId !== 'string' || body.uploadId.trim().length === 0) {
    errors.push({ field: 'uploadId', message: 'is required' });
  } else if (body.uploadId.trim().length > 80) {
    errors.push({ field: 'uploadId', message: 'must be 80 characters or fewer' });
  } else {
    value.uploadId = body.uploadId.trim();
  }

  const box = body.box;
  if (!box || typeof box !== 'object' || Array.isArray(box)) {
    errors.push({ field: 'box', message: 'is required' });
  } else {
    const clean = {};
    for (const field of ['x', 'y', 'width', 'height']) {
      const raw = box[field];
      if (typeof raw !== 'number' || !Number.isFinite(raw)) {
        errors.push({ field: `box.${field}`, message: 'must be a number' });
        continue;
      }
      if (field === 'width' || field === 'height') {
        if (raw <= 0 || raw > 1) {
          errors.push({ field: `box.${field}`, message: 'must be greater than 0 and at most 1' });
          continue;
        }
      } else if (raw < 0 || raw > 1) {
        errors.push({ field: `box.${field}`, message: 'must be between 0 and 1' });
        continue;
      }
      clean[field] = raw;
    }
    value.box = clean;
  }

  return { value, errors };
}

module.exports = { cropRegion };
