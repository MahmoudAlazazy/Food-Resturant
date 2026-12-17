# Madar Food API

API for the Madar Food app and the POS. Data lives in Postgres: the schema is
versioned in `src/db/migrations/`, the store is hydrated from the database at
boot, and every write is committed before the API answers. With no
`DATABASE_URL` the API still runs on the in-memory seed, which is how the tests
run.

## Run

```bash
cd backend
cp .env.example .env      # PORT, NODE_ENV, CORS_ORIGIN, API_PREFIX, DATABASE_URL
npm install
npm start                 # http://localhost:8080
npm run seed              # rebuilds the seed, safe to run again
```

- `GET /health`
- `GET /docs` (Swagger UI) and `GET /docs.json`
- Everything else lives under `API_PREFIX` (default `/api`).

## Database

`DATABASE_URL` is the only switch. With it, boot runs the migrations, loads every
row back into the store, writes the seed in when the database is empty, and
serves requests from memory with a write-through to Postgres; without it the API
behaves exactly as it did before, in memory, and nothing is persisted.

- `src/db/migrate.js` applies each `src/db/migrations/*.sql` once, in filename
  order, inside its own transaction, and records it in `schema_migrations`.
- `src/db/hydrate.js` reads the tables back into the store in `position` order,
  so a restart comes back with the same rows in the same order.
- `src/db/persist.js` is the write side: each repository mutation queues its SQL,
  and `middleware/persistenceBarrier.js` holds the HTTP response until the queue
  is empty. A caller only gets a 2xx once Postgres has the change; if the write
  failed it gets a 503 `storage_unavailable` instead.
- `src/db/pool.js` opens the pool and decides TLS: external hosts (a Render
  external URL, Supabase) get `ssl`, an internal Render host does not.

Every table keeps the record's full shape in a `data jsonb` column next to the
columns the API filters on (ids, `restaurant_id`, `email`, `status`,
`position`), so a row read back out of the database is the exact object the API
used to keep in memory and no response body changes shape.

Product photos live in `uploads.body` (`bytea`) and are served from the same
`/api/uploads/:file` URL, because a Render web service's filesystem is wiped on
every deploy.

```bash
DATABASE_URL=postgres://... npm run seed                 # write the generated catalog in
DATABASE_URL=postgres://... node scripts/db-report.js    # what the database holds
```

## Durability check

```bash
node scripts/verify-durability.js snapshot https://madar-food-api.onrender.com /tmp/before.json
# restart or redeploy the service
node scripts/verify-durability.js compare  https://madar-food-api.onrender.com /tmp/before.json
```

`snapshot` registers a shopper, saves a phone, an address, a card, fills the
cart, places an order and uploads a product photo, then records the whole
catalog. `compare` signs that shopper back in after the restart and checks every
one of those rows is still there, plus that all twelve restaurants, their covers
and their menus came back.

## Layers

```
routes      -> path + DTO validation + controller
controllers -> read the request, call one service, write the response
services    -> the rules (totals, filtering, order placement)
repositories-> every read and write of the data (the only place that touches the store)
```

`config/index.js` reads and checks the environment once; nothing else reads `process.env`.
Every error leaves through `middleware/errorHandler.js` in one shape:
`{ "error": { "code", "message", "details" } }`.

## Tests

```bash
npm test
```

Runs the DTO rules, the order totals and the error envelope with `node:test`.
No server and no network needed; the store resets between tests.

## Seeding merchant menus

The four merchant restaurants, their accounts, categories and menus are part of
the database: the boot seed writes them in when the `restaurant_accounts` table
is empty, and `POST /api/admin/seed` runs the same seeder on a running API. To
force a re-seed:

```bash
MADAR_ADMIN_KEY=<admin key> python3 backend/scripts/seed-merchants.py
```

That script calls `POST /api/admin/seed`, which runs the same seeder, so the
two can never drift. It registers Trattoria Napoli, Shawarma & Grill House,
Crispy Chicken Co. and Sweet & Sip (password `strongpass123`) with their own
categories, menus and images from `public/images/dishes`. Re-running is safe:
existing accounts are reused and duplicate categories or dishes are skipped.
