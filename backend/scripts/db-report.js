'use strict';

/**
 * Prints what the database actually holds, straight from Postgres.
 *
 *   DATABASE_URL=postgres://... node scripts/db-report.js
 */

const db = require('../src/db/pool');

const TABLES = [
  'schema_migrations',
  'users',
  'accounts',
  'addresses',
  'payment_methods',
  'cart_items',
  'orders',
  'restaurant_accounts',
  'restaurants',
  'categories',
  'dishes',
  'offers',
  'governorates',
  'centers',
  'uploads',
  'counters',
];

async function main() {
  if (!db.enabled) {
    console.error('DATABASE_URL is not set');
    process.exit(1);
  }
  const { rows } = await db.query(
    `select relname as table, n_live_tup as approx_rows
       from pg_stat_user_tables
      where schemaname = 'public'
      order by relname`,
  );
  console.log('table                 rows (approx)');
  for (const row of rows) {
    console.log(`${String(row.table).padEnd(22)}${row.approx_rows}`);
  }

  const counts = {};
  for (const table of TABLES) {
    const { rows: exact } = await db.query(`select count(*)::int as n from ${table}`);
    counts[table] = exact[0].n;
  }
  console.log('\nexact counts');
  for (const [table, count] of Object.entries(counts)) {
    console.log(`${table.padEnd(22)}${count}`);
  }

  const migrations = await db.query('select id, applied_at from schema_migrations order by id');
  console.log('\nmigrations');
  for (const row of migrations.rows) {
    console.log(`${row.id}  ${row.applied_at.toISOString()}`);
  }
  await db.close();
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
