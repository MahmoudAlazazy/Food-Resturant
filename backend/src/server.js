'use strict';

const createApp = require('./app');
const config = require('./config');

const app = createApp();

app.listen(config.port, () => {
  // eslint-disable-next-line no-console
  console.log(`madar-food-api listening on ${config.port} (${config.env})`);
});
