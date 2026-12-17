'use strict';

/**
 * Stops two dishes of one menu showing the same photograph.
 *
 *   DATABASE_URL=... node scripts/dedupe-dish-photos.js [--dry-run]
 *
 * The demo data used to hand out a picture at random, so a shop's menu could
 * show the same photo twice. This walks every restaurant's dishes in menu
 * order, keeps the first use of a photo and, for every later repeat inside the
 * same restaurant, hands the dish the next unused picture of its own kind from
 * public/images/pool. A dish whose picture is not a pool photo is left alone.
 *
 * Only `dishes.data.image` is written. A second run changes nothing.
 */

const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');

const DRY_RUN = process.argv.includes('--dry-run');
const POOL_DIR = path.join(__dirname, '..', 'public', 'images', 'pool');
const MANIFEST = JSON.parse(fs.readFileSync(path.join(POOL_DIR, 'manifest.json'), 'utf8'));

/** dir -> file list, from the pool manifest. */
const POOL_FILES = Object.fromEntries(
  Object.entries(MANIFEST.types)
    .filter(([, rows]) => rows.length > 0)
    .map(([type, rows]) => [type, rows.map((row) => row.file)]),
);

/** The pool directory a photo URL points at, or null when it is not a pool photo. */
function poolDirOf(image) {
  const match = /\/images\/pool\/([^/]+)\/([^/?#]+)$/.exec(String(image ?? ''));
  if (!match) return null;
  return POOL_FILES[match[1]] ? { dir: match[1], file: match[2] } : null;
}

function connectionString() {
  if (process.env.DATABASE_URL) return process.env.DATABASE_URL;
  try {
    return fs.readFileSync('/tmp/live.url', 'utf8').trim();
  } catch (error) {
    return '';
  }
}

async function main() {
  const url = connectionString();
  if (!url) {
    console.error('DATABASE_URL is not set');
    process.exit(1);
  }
  const client = new Client({ connectionString: url, ssl: { rejectUnauthorized: false } });
  await client.connect();

  const { rows } = await client.query(
    'select id, restaurant_id, data->>\'image\' as image from dishes order by restaurant_id, position, id',
  );

  /** restaurant_id -> set of picture files already used there. */
  const used = new Map();
  const changes = [];
  for (const row of rows) {
    const photo = poolDirOf(row.image);
    if (!photo) continue;
    const seen = used.get(row.restaurant_id) ?? new Set();
    used.set(row.restaurant_id, seen);
    if (!seen.has(photo.file)) {
      seen.add(photo.file);
      continue;
    }
    const files = POOL_FILES[photo.dir];
    const free = files.find((file) => !seen.has(file));
    if (!free) continue; // that kind's pool is used up in this menu: leave it
    seen.add(free);
    const next = String(row.image).replace(`/${photo.file}`, `/${free}`);
    changes.push({ id: row.id, from: row.image, to: next });
  }

  console.log(
    JSON.stringify(
      {
        restaurants: used.size,
        dishes: rows.length,
        repeats: changes.length,
        dryRun: DRY_RUN,
        sample: changes.slice(0, 5),
      },
      null,
      2,
    ),
  );
  if (DRY_RUN || changes.length === 0) {
    await client.end();
    return;
  }

  await client.query('begin');
  try {
    for (const change of changes) {
      await client.query(
        "update dishes set data = jsonb_set(data, '{image}', to_jsonb($2::text)) where id = $1",
        [change.id, change.to],
      );
    }
    await client.query('commit');
  } catch (error) {
    await client.query('rollback');
    throw error;
  }
  console.log(`updated ${changes.length} dish pictures`);
  await client.end();
}

main().catch((error) => {
  console.error('repair failed:', error.message);
  process.exit(1);
});
