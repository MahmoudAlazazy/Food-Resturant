'use strict';

/** A stable id fragment from a name, so "عصير مانجو" always maps to one id. */
function slug(value) {
  return String(value ?? '')
    .toLowerCase()
    .trim()
    .replace(/&/g, 'and')
    .replace(/[^\p{L}\p{N}]+/gu, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60);
}

module.exports = { slug };
