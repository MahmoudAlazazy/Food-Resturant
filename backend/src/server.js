'use strict';

const createApp = require('./app');
const config = require('./config');
const db = require('./db');
const persist = require('./db/persist');
const { runSeed } = require('./seed');
const merchantSeedService = require('./services/merchantSeed.service');
const demoOrdersService = require('./services/demoOrders.service');

/**
 * Boot order: bring the database up (migrations), load the store from it, seed
 * only what is missing, and only then accept traffic. A restart, an idle
 * spin-down or a redeploy therefore comes back with the same data it left.
 */
async function boot() {
  const state = await db.start();

  if (!state.enabled) {
    // No DATABASE_URL: the in-memory seed serves the request, as in the tests.
    // eslint-disable-next-line no-console
    console.log('no DATABASE_URL: serving the in-memory seed');
  } else {
    // eslint-disable-next-line no-console
    console.log(
      `postgres ready (${state.applied.length} migration(s) applied): ${JSON.stringify(state.counts)}`,
    );
    if (state.empty) {
      // eslint-disable-next-line no-console
      console.log('empty database: writing the seed in', runSeed());
    }
  }

  const seeded = merchantSeedService.seedIfEmpty();
  if (!seeded.skipped) {
    // eslint-disable-next-line no-console
    console.log(
      `seeded ${seeded.merchants} merchants, ${seeded.categories} categories, ${seeded.dishes} dishes`,
    );
  }
  const demoOrders = demoOrdersService.seedIfEmpty();
  if (!demoOrders.skipped) {
    // eslint-disable-next-line no-console
    console.log(`seeded ${demoOrders.orders} demo orders on the merchant restaurants`);
  }
  await persist.flush();

  const app = createApp();
  const server = app.listen(config.port, () => {
    // eslint-disable-next-line no-console
    console.log(`madar-food-api listening on ${config.port} (${config.env})`);
  });

  const shutdown = (signal) => {
    // eslint-disable-next-line no-console
    console.log(`${signal} received: flushing writes and closing`);
    const done = () => db.stop().then(() => process.exit(0), () => process.exit(1));
    server.close(done);
    setTimeout(() => process.exit(1), 10_000).unref();
  };
  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));
}

boot().catch((error) => {
  // eslint-disable-next-line no-console
  console.error('boot failed:', error.message);
  process.exit(1);
});
