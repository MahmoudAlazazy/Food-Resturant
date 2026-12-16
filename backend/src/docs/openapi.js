'use strict';

/** Minimal OpenAPI description served at /docs.json. */
const openapi = {
  openapi: '3.0.3',
  info: { title: 'Madar Food API', version: '1.0.0' },
  servers: [{ url: '/' }],
  paths: {
    '/health': { get: { summary: 'Liveness', responses: { 200: { description: 'ok' } } } },
    '/api/home': { get: { summary: 'Home feed', responses: { 200: { description: 'ok' } } } },
    '/api/categories': { get: { summary: 'Categories', responses: { 200: { description: 'ok' } } } },
    '/api/restaurants': {
      get: {
        summary: 'Restaurants',
        parameters: [
          { name: 'q', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'ok' } },
      },
    },
    '/api/restaurants/{id}': {
      get: {
        summary: 'One restaurant with its menu',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 404: { description: 'not found' } },
      },
    },
    '/api/dishes': {
      get: {
        summary: 'Dishes',
        parameters: [
          { name: 'restaurantId', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
          { name: 'q', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'ok' } },
      },
    },
    '/api/dishes/{id}': {
      get: {
        summary: 'One dish',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 404: { description: 'not found' } },
      },
    },
    '/api/offers': { get: { summary: 'Offers', responses: { 200: { description: 'ok' } } } },
    '/api/me': {
      get: { summary: 'Profile', responses: { 200: { description: 'ok' } } },
      patch: { summary: 'Update profile', responses: { 200: { description: 'ok' } } },
    },
    '/api/me/addresses': { get: { summary: 'Addresses', responses: { 200: { description: 'ok' } } } },
    '/api/me/payment-methods': {
      get: { summary: 'Payment methods', responses: { 200: { description: 'ok' } } },
    },
    '/api/me/orders': {
      get: {
        summary: 'Orders',
        parameters: [{ name: 'status', in: 'query', schema: { type: 'string', enum: ['active', 'past'] } }],
        responses: { 200: { description: 'ok' } },
      },
    },
    '/api/me/cart': {
      get: { summary: 'Cart', responses: { 200: { description: 'ok' } } },
      put: { summary: 'Replace the cart', responses: { 200: { description: 'ok' } } },
    },
    '/api/orders': { post: { summary: 'Place an order', responses: { 201: { description: 'created' } } } },
    '/api/orders/{id}': {
      get: {
        summary: 'One order',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 404: { description: 'not found' } },
      },
    },
    '/api/auth/login': { post: { summary: 'Sign in', responses: { 200: { description: 'ok' } } } },
    '/api/auth/register': { post: { summary: 'Create account', responses: { 201: { description: 'created' } } } },
    '/api/auth/forgot-password': { post: { summary: 'Send a code', responses: { 200: { description: 'ok' } } } },
    '/api/auth/verify-code': { post: { summary: 'Check a code', responses: { 200: { description: 'ok' } } } },
    '/api/auth/reset-password': { post: { summary: 'Set a new password', responses: { 200: { description: 'ok' } } } },
  },
};

module.exports = openapi;
