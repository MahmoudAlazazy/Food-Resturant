'use strict';

/**
 * Rewrites image urls stored against a wrong origin (typically
 * http://localhost:8080 from a seed run on a developer machine) onto the
 * public base url, in place, for every catalog row that carries one.
 *
 *   PUBLIC_BASE_URL=https://madar-food-api.onrender.com node scripts/fix-image-origins.js
 *
 * The API also normalises these at read time (src/domain/media.js), so the app
 * is correct even before this runs; this cleans the stored rows too, which is
 * what the POS and any direct database reader sees.
 */

const fs = require('fs');
const { Client } = require('pg');

const BASE = (process.env.PUBLIC_BASE_URL ?? 'https://madar-food-api.onrender.com').replace(/\/+$/, '');
const LOCAL = /^https?:\/\/(localhost|127\.0\.0\.1|0\.0\.0\.0)(:\d+)?/i;

async function main() {
  let connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    try {
      connectionString = fs.readFileSync('/tmp/live.url', 'utf8').trim();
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
  const tables = ['dishes', 'categories', 'restaurants', 'offers', 'restaurant_accounts', 'users'];
  const fixed = {};
  try {
    await client.query('begin');
    for (const table of tables) {
      const rows = await client.query(
        `select id, data->>'image' as image from ${table} where data ? 'image' and data->>'image' ~* '^https?://(localhost|127\\.0\\.0\\.1|0\\.0\\.0\\.0)'`,
      );
      for (const row of rows.rows) {
        const next = String(row.image).replace(LOCAL, BASE);
        await client.query(
          `update ${table} set data = jsonb_set(data, '{image}', to_jsonb($2::text)) where id = $1`,
          [row.id, next],
        );
      }
      fixed[table] = rows.rows.length;
    }
    await client.query('commit');
  } catch (error) {
    await client.query('rollback');
    throw error;
  } finally {
    await client.end();
  }
  console.log(JSON.stringify({ base: BASE, fixed }, null, 2));
}

main().catch((error) => {
  console.error('repair failed:', error.message);
  process.exit(1);
});
