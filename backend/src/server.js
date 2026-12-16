'use strict';

const createApp = require('./app');
const config = require('./config');
const merchantSeedService = require('./services/merchantSeed.service');

// The store lives in memory, so a restart empties it. Rebuild the demo
// merchants here instead of leaving the site with nothing to show.
const seeded = merchantSeedService.seedIfEmpty();
if (!seeded.skipped) {
  // eslint-disable-next-line no-console
  console.log(
    `seeded ${seeded.merchants} merchants, ${seeded.categories} categories, ${seeded.dishes} dishes`,
  );
}

const app = createApp();

app.listen(config.port, () => {
  // eslint-disable-next-line no-console
  console.log(`madar-food-api listening on ${config.port} (${config.env})`);
});
