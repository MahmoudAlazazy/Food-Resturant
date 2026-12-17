'use strict';

const { Pool } = require('pg');
const config = require('../config');

/**
 * The Postgres connection.
 *
 * The API can still boot without a database: tests and a bare local server run
 * on the in-memory seed alone. Everything that writes checks `enabled` first,
 * so the same code serves both. Production always sets DATABASE_URL.
 */
const enabled = config.databaseUrl.length > 0;

/** External hosts (Render's public URL, Supabase, a managed Postgres) need TLS. */
function sslOption(connectionString) {
  if (process.env.PGSSL === 'disable') return false;
  let host = '';
  let mode = '';
  try {
    const url = new URL(connectionString);
    host = url.hostname;
    mode = url.searchParams.get('sslmode') ?? '';
  } catch (_) {
    return false;
  }
  if (mode === 'disable') return false;
  if (mode === 'require' || mode === 'prefer' || mode === 'verify-ca' || mode === 'verify-full') {
    return { rejectUnauthorized: false };
  }
  // Render's internal host is a bare name (dpg-xxxx-a); anything with a dot is
  // reached over the internet, where the certificate is not ours to verify.
  return host.includes('.') ? { rejectUnauthorized: false } : false;
}

const pool = enabled
  ? new Pool({
      connectionString: config.databaseUrl,
      ssl: sslOption(config.databaseUrl),
      max: Number(process.env.PG_POOL_SIZE ?? 5),
      idleTimeoutMillis: 30_000,
      connectionTimeoutMillis: 15_000,
    })
  : null;

if (pool) {
  pool.on('error', (error) => {
    // eslint-disable-next-line no-console
    console.error('[db] idle client error:', error.message);
  });
}

async function query(text, params = []) {
  if (!pool) throw new Error('No database configured');
  return pool.query(text, params);
}

/** Runs `work` on one checked-out client, for statements that must share a transaction. */
async function withClient(work) {
  if (!pool) throw new Error('No database configured');
  const client = await pool.connect();
  try {
    return await work(client);
  } finally {
    client.release();
  }
}

async function close() {
  if (pool) await pool.end();
}

module.exports = { enabled, pool, query, withClient, close };
