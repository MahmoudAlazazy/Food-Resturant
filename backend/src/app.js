'use strict';

const express = require('express');
const cors = require('cors');
const config = require('./config');
const routes = require('./routes');
const notFound = require('./middleware/notFound');
const errorHandler = require('./middleware/errorHandler');
const openapi = require('./docs/openapi');
const docsPage = require('./docs/page');

/** Builds the express app. Every concern is mounted here, in order. */
function createApp() {
  const app = express();
  app.disable('x-powered-by');
  app.use(express.json({ limit: '200kb' }));
  app.use(cors({ origin: config.corsOrigin === '*' ? true : config.corsOrigin.split(',') }));

  app.get('/health', (req, res) => res.json({ status: 'ok', env: config.env }));
  app.get('/docs.json', (req, res) => res.json(openapi));
  app.get('/docs', (req, res) => res.type('html').send(docsPage));
  app.use(config.apiPrefix, routes);

  app.use(notFound);
  app.use(errorHandler);
  return app;
}

module.exports = createApp;
