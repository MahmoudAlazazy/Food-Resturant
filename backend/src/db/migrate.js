'use strict';

const fs = require('node:fs');
const path = require('node:path');
const db = require('./pool');

const MIGRATIONS_DIR = path.join(__dirname, 'migrations');

/**
 * Schema migrations, applied in filename order.
 *
 * Each `.sql` file runs once, inside its own transaction, and its name is
 * recorded in `schema_migrations`. A file that has already run is never applied
 * again, so a deploy can call this every time it boots.
 */
async function migrate() {
  if (!db.enabled) return { applied: [], skipped: true };

  await db.query(`
    create table if not exists schema_migrations (
      id text primary key,
      applied_at timestamptz not null default now()
    )
  `);

  const files = fs
    .readdirSync(MIGRATIONS_DIR)
    .filter((name) => name.endsWith('.sql'))
    .sort();

  const done = new Set(
    (await db.query('select id from schema_migrations')).rows.map((row) => row.id),
  );

  const applied = [];
  for (const file of files) {
    if (done.has(file)) continue;
    const sql = fs.readFileSync(path.join(MIGRATIONS_DIR, file), 'utf8');
    await db.withClient(async (client) => {
      try {
        await client.query('begin');
        await client.query(sql);
        await client.query('insert into schema_migrations (id) values ($1)', [file]);
        await client.query('commit');
      } catch (error) {
        await client.query('rollback');
        throw new Error(`Migration ${file} failed: ${error.message}`);
      }
    });
    applied.push(file);
  }
  return { applied, skipped: false };
}

module.exports = migrate;
