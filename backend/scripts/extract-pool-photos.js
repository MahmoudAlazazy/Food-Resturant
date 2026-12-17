'use strict';

/**
 * Copies the drinks, coffee and dessert photos out of the typed demo photo
 * pool (the uploads table) into public/images/dishes, so the static merchant
 * seed can use real photographs instead of drawn placeholders.
 *
 *   DATABASE_URL=... node scripts/extract-pool-photos.js
 *
 * The pool is built as 12 types of 10 photos: ids 81-90 are desserts,
 * 101-110 drinks and 111-120 coffee. The files land as dessert-1.png ...
 * coffee-10.png and are committed with the API.
 */

const fs = require('fs');
const path = require('path');
const { Client } = require('pg');

const OUT = path.join(__dirname, '..', 'public', 'images', 'dishes');
const RANGES = [
  ['dessert', 81, 90],
  ['juice', 101, 110],
  ['coffee', 111, 120],
];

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
  const written = [];
  try {
    for (const [kind, from, to] of RANGES) {
      for (let id = from; id <= to; id += 1) {
        const source = 'demo-photo-' + id + '.png';
        const row = await client.query('select body from uploads where name = $1', [source]);
        if (row.rows.length === 0) {
          console.log('missing', source);
          continue;
        }
        const name = kind + '-' + (id - from + 1) + '.png';
        fs.writeFileSync(path.join(OUT, name), row.rows[0].body);
        written.push(name);
      }
    }
  } finally {
    await client.end();
  }
  console.log(JSON.stringify({ written: written.length, files: written }, null, 2));
}

main().catch((error) => {
  console.error('extract failed:', error.message);
  process.exit(1);
});
