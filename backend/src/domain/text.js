'use strict';

/**
 * Arabic-aware matching for the admin lists.
 *
 * A shopper types "مشويات" and a merchant is stored as "مشويّات": without
 * normalisation the search misses half the catalog and looks broken. The same
 * helpers drop the spaces and dashes from a phone number so "010 1234 5678"
 * finds "01012345678".
 */
const DIACRITICS = /[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]/g;

/** Lowercase, strip Arabic diacritics, and fold the letters Arabic types loosely. */
function normalize(value) {
  return String(value ?? '')
    .toLowerCase()
    .replace(DIACRITICS, '')
    .replace(/[\u0623\u0625\u0622]/g, '\u0627') // أ إ آ -> ا
    .replace(/\u0629/g, '\u0647') // ة -> ه
    .replace(/\u0649/g, '\u064A') // ى -> ي
    .replace(/\u0640/g, '') // tatweel
    .replace(/\s+/g, ' ')
    .trim();
}

/** Digits only, so a phone typed with spaces or dashes still matches. */
function digits(value) {
  return String(value ?? '').replace(/\D+/g, '');
}

/** True when any of the fields contains the query, Arabic and phone aware. */
function matches(query, fields) {
  const needle = normalize(query);
  if (!needle) return true;
  const haystack = fields.filter(Boolean).map(normalize).join(' ');
  if (haystack.includes(needle)) return true;
  const needleDigits = digits(query);
  if (needleDigits.length >= 3) {
    return fields.filter(Boolean).some((field) => digits(field).includes(needleDigits));
  }
  return false;
}

module.exports = { normalize, digits, matches };
