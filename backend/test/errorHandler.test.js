'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

const errorHandler = require('../src/middleware/errorHandler');
const ApiError = require('../src/errors/ApiError');

function fakeResponse() {
  return {
    headersSent: false,
    statusCode: null,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
  };
}

test('an ApiError keeps its status, code and details', () => {
  const res = fakeResponse();
  errorHandler(
    ApiError.badRequest('validation_failed', 'The request has invalid fields', [
      { field: 'email', message: 'must be a valid email' },
    ]),
    {},
    res,
    () => {},
  );

  assert.equal(res.statusCode, 400);
  assert.deepEqual(res.body, {
    error: {
      code: 'validation_failed',
      message: 'The request has invalid fields',
      details: [{ field: 'email', message: 'must be a valid email' }],
    },
  });
});

test('an unknown error becomes a 500 with the same envelope and no internals', () => {
  const res = fakeResponse();
  errorHandler(new Error('database password is wrong'), {}, res, () => {});

  assert.equal(res.statusCode, 500);
  assert.equal(res.body.error.code, 'internal_error');
  assert.equal(res.body.error.message, 'Something went wrong');
  assert.deepEqual(res.body.error.details, []);
});

test('a response that already started is handed to the next handler', () => {
  const res = fakeResponse();
  res.headersSent = true;
  let forwarded = null;

  errorHandler(new Error('late'), {}, res, (error) => {
    forwarded = error;
  });

  assert.equal(forwarded.message, 'late');
  assert.equal(res.statusCode, null);
});
