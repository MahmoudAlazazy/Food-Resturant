'use strict';

/** Small helpers shared by the DTO validators. */
const isNonEmptyString = (value) => typeof value === 'string' && value.trim().length > 0;

const isPositiveInt = (value) => Number.isInteger(value) && value > 0;

const isEmail = (value) => typeof value === 'string' && /^[\w.+-]+@[\w-]+\.[\w.-]+$/.test(value);

function text(value, { field, min = 1, max = 200 }) {
  if (!isNonEmptyString(value)) {
    return { error: { field, message: 'is required' } };
  }
  const trimmed = value.trim();
  if (trimmed.length < min || trimmed.length > max) {
    return { error: { field, message: `must be between ${min} and ${max} characters` } };
  }
  return { value: trimmed };
}

module.exports = { isNonEmptyString, isPositiveInt, isEmail, text };
