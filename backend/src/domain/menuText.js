'use strict';

/**
 * Reading prices and names off a paper menu.
 *
 * A printed Arabic menu mixes digit systems, currency words and thousands
 * separators: ٤٥، ٤٥٫٠٠، 45 ج.م، 1,250 جنيه. The reader keeps the raw text it
 * saw so the review screen can show it, and this module turns that text into a
 * whole number of EGP. Anything it cannot read with certainty becomes null,
 * which the review screen shows as an empty field to fill, never as a guess.
 */

const ARABIC_INDIC = /[\u0660-\u0669]/g;
const EXTENDED_ARABIC_INDIC = /[\u06F0-\u06F9]/g;

/** Every digit system a menu may use, as Western digits. */
function toWesternDigits(value) {
  return String(value ?? '')
    .replace(ARABIC_INDIC, (digit) => String(digit.charCodeAt(0) - 0x0660))
    .replace(EXTENDED_ARABIC_INDIC, (digit) => String(digit.charCodeAt(0) - 0x06f0))
    .replace(/[\u066B]/g, '.') // Arabic decimal separator
    .replace(/[\u066C]/g, ','); // Arabic thousands separator
}

/** Prices above this are a misread, not a price. */
const MAX_PRICE = 1000000;

/**
 * @param {string|number|null|undefined} raw what the menu prints
 * @returns {number|null} whole EGP, or null when it cannot be read
 */
function parsePrice(raw) {
  if (typeof raw === 'number' && Number.isFinite(raw)) {
    return raw > 0 && raw <= MAX_PRICE ? Math.round(raw) : null;
  }
  if (typeof raw !== 'string') return null;
  let text = toWesternDigits(raw).trim();
  if (text === '') return null;

  // Drop currency words and separators that are not part of the number.
  text = text
    .replace(/جنيه|جنيها|ج\.?م|egp|le\b|pounds?/gi, ' ')
    .replace(/[٠-٩]/g, ' ')
    .trim();

  const match = text.match(/\d[\d.,\s]*\d|\d/);
  if (!match) return null;
  let number = match[0].replace(/\s/g, '');

  // "1,250" and "1.250" are thousands; "45.5" is a fraction.
  if (/^\d{1,3}([.,]\d{3})+$/.test(number)) {
    number = number.replace(/[.,]/g, '');
  } else {
    number = number.replace(/,/g, '.');
  }
  const value = Number(number);
  if (!Number.isFinite(value) || value <= 0 || value > MAX_PRICE) return null;
  return Math.round(value);
}

/** A dish or category name as printed, without the stray punctuation around it. */
function cleanName(raw) {
  return String(raw ?? '')
    .replace(/\s+/g, ' ')
    .replace(/^[\s.,،:؛\-–—]+/, '')
    .replace(/[\s.,،:؛\-–—]+$/, '')
    .trim()
    .slice(0, 80);
}

/** A description as printed, or an empty string. */
function cleanDescription(raw) {
  return String(raw ?? '')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 500);
}

/**
 * The sizes a dish is sold in, as the app reads them: a label and what it adds
 * to the dish price.
 *
 * The menu prints a price per portion, so the dish's own price is the cheapest
 * portion and every other portion adds the difference. That keeps
 * `priceEgp + extraEgp` equal to the number printed on the paper for every size,
 * and it means the cheapest size carries extraEgp 0.
 *
 * @returns {{sizes:{label:string,extraEgp:number}[], priceEgp:number|null, unreadable:boolean}}
 */
function normalizeSizes(rawSizes) {
  if (!Array.isArray(rawSizes) || rawSizes.length === 0) {
    return { sizes: [], priceEgp: null, unreadable: false };
  }
  const parsed = [];
  let unreadable = false;
  for (const raw of rawSizes) {
    if (!raw || typeof raw !== 'object') continue;
    const label = cleanName(raw.label);
    const price = parsePrice(raw.priceText ?? raw.price);
    if (label === '' || price === null) {
      unreadable = true;
      continue;
    }
    parsed.push({ label, price });
  }
  if (parsed.length === 0) return { sizes: [], priceEgp: null, unreadable: true };

  const cheapest = parsed.reduce((low, size) => (size.price < low.price ? size : low), parsed[0]);
  const sizes = parsed
    .map((size) => ({ label: size.label, extraEgp: size.price - cheapest.price }))
    .sort((a, b) => a.extraEgp - b.extraEgp);
  return { sizes, priceEgp: cheapest.price, unreadable };
}

module.exports = { toWesternDigits, parsePrice, cleanName, cleanDescription, normalizeSizes, MAX_PRICE };
