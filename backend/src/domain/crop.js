'use strict';

/**
 * Where a region of a page is, in pixels.
 *
 * The importer detects a dish picture on a photographed menu page and knows only
 * a box as a fraction of the page (0 to 1 on each axis), because that is what a
 * vision model returns and it survives any resolution. Turning that into a crop
 * is the one place that decides whether the region is worth keeping: a box that
 * lands off the page, comes out tiny, or is a long thin sliver (a line of text
 * rather than a picture) is refused, and the caller marks that dish as having no
 * photo instead of shipping a smear.
 */

const DEFAULTS = Object.freeze({
  /** Grow the box slightly so a tight detector box does not cut the food. */
  margin: 0.03,
  /** Below this on either side the crop is not usable at card size. */
  minSide: 48,
  /** Wider than this (or taller than its inverse) is text, not a picture. */
  maxAspect: 3.5,
});

const isFraction = (value) => typeof value === 'number' && Number.isFinite(value);

function clamp(value, low, high) {
  return Math.min(high, Math.max(low, value));
}

/**
 * @param {{x:number,y:number,width:number,height:number}} box fractions of the page
 * @param {{width:number,height:number}} page pixel size
 * @returns {{ok:true,rect:{left:number,top:number,width:number,height:number}}
 *          |{ok:false,reason:'invalid_box'|'outside_page'|'too_small'|'aspect'}}
 */
function boxToPixels(box, page, options = {}) {
  const { margin, minSide, maxAspect } = { ...DEFAULTS, ...options };
  if (!box || !page) return { ok: false, reason: 'invalid_box' };
  const { x, y, width, height } = box;
  if (![x, y, width, height].every(isFraction)) return { ok: false, reason: 'invalid_box' };
  if (width <= 0 || height <= 0) return { ok: false, reason: 'invalid_box' };
  if (!Number.isFinite(page.width) || !Number.isFinite(page.height)) {
    return { ok: false, reason: 'invalid_box' };
  }

  // A model can return a box that starts off the page or overruns it; clamp
  // rather than trust, so the crop can never ask for pixels that do not exist.
  const left = clamp(x, 0, 1);
  const top = clamp(y, 0, 1);
  const right = clamp(x + width, 0, 1);
  const bottom = clamp(y + height, 0, 1);
  if (right - left <= 0 || bottom - top <= 0) return { ok: false, reason: 'outside_page' };

  const grown = {
    left: clamp(left - width * margin, 0, 1),
    top: clamp(top - height * margin, 0, 1),
    right: clamp(right + width * margin, 0, 1),
    bottom: clamp(bottom + height * margin, 0, 1),
  };

  const pageWidth = Math.floor(page.width);
  const pageHeight = Math.floor(page.height);
  const px = {
    left: Math.round(grown.left * pageWidth),
    top: Math.round(grown.top * pageHeight),
  };
  px.width = Math.round((grown.right - grown.left) * pageWidth);
  px.height = Math.round((grown.bottom - grown.top) * pageHeight);

  // Integer rounding can push the far edge one pixel past the page.
  px.width = Math.min(px.width, pageWidth - px.left);
  px.height = Math.min(px.height, pageHeight - px.top);
  if (px.width <= 0 || px.height <= 0) return { ok: false, reason: 'outside_page' };
  if (px.width < minSide || px.height < minSide) return { ok: false, reason: 'too_small' };

  const aspect = px.width / px.height;
  if (aspect > maxAspect || aspect < 1 / maxAspect) return { ok: false, reason: 'aspect' };

  return { ok: true, rect: px };
}

module.exports = { boxToPixels, DEFAULTS };
