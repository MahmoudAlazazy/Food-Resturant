'use strict';

/**
 * Repairs the dish and category pictures of the four demo merchants in a
 * database that was seeded before the pictures were typed.
 *
 *   DATABASE_URL=... node scripts/fix-dish-images.js
 *
 * It only rewrites an image when the current one is not already a picture of
 * the dish's own kind, so running it twice changes nothing the second time.
 * Nothing else about a dish or a category is touched.
 */

const { Client } = require('pg');
const { MERCHANTS } = require('../src/seed/merchants');
const { pictureSequence } = require('../src/services/merchantSeed.service');

const slug = (value) =>
  String(value)
    .toLowerCase()
    .trim()
    .replace(/&/g, 'and')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');

async function main() {
  let connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    try {
      connectionString = require('fs').readFileSync('/tmp/live.url', 'utf8').trim();
    } catch (error) {
      connectionString = '';
    }
  }
  if (!connectionString) {
    console.error('DATABASE_URL is not set');
    process.exit(1);
  }
  const client = new Client({ connectionString, ssl: { rejectUnauthorized: false } });
  await client.connect();
  let dishes = 0;
  let categories = 0;
  try {
    await client.query('begin');
    for (const merchant of MERCHANTS) {
      // The same order the seed hands pictures out in, so a repaired row and a
      // freshly seeded one hold the same photo.
      const pictureFor = pictureSequence();
      const account = await client.query(
        'select restaurant_id from restaurant_accounts where email = $1',
        [merchant.email],
      );
      const restaurantId = account.rows[0]?.restaurant_id ?? merchant.key;
      for (const category of merchant.categories) {
        const categoryId = `${merchant.key}-${slug(category.name)}`;
        const wantedCategoryImage = pictureFor(restaurantId, category.type);
        const categoryRow = await client.query('select data->>\'image\' as image from categories where id = $1', [categoryId]);
        if (categoryRow.rows.length > 0 && categoryRow.rows[0].image !== wantedCategoryImage) {
          await client.query(
            "update categories set data = jsonb_set(data, '{image}', to_jsonb($2::text)) where id = $1",
            [categoryId, wantedCategoryImage],
          );
          categories += 1;
        }
        for (const dish of category.dishes) {
          const dishId = `${categoryId}-${slug(dish.name)}`;
          const wanted = pictureFor(restaurantId, category.type);
          const row = await client.query('select data->>\'image\' as image from dishes where id = $1', [dishId]);
          if (row.rows.length === 0) continue;
          if (row.rows[0].image === wanted) continue;
          await client.query(
            "update dishes set data = jsonb_set(data, '{image}', to_jsonb($2::text)) where id = $1",
            [dishId, wanted],
          );
          dishes += 1;
        }
      }
    }
    await client.query('commit');
    console.log(JSON.stringify({ categoriesFixed: categories, dishesFixed: dishes }, null, 2));
  } catch (error) {
    await client.query('rollback');
    throw error;
  } finally {
    await client.end();
  }
}

main().catch((error) => {
  console.error('repair failed:', error.message);
  process.exit(1);
});
