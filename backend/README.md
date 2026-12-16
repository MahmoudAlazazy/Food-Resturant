# Madar Food API

Generated-data API for the Madar Food app. No database in this stage: the seed in
`src/seed/data.js` is loaded into memory at boot, so a deploy is free and never
waits on a database.

## Run

```bash
cd backend
cp .env.example .env      # PORT, NODE_ENV, CORS_ORIGIN, API_PREFIX
npm install
npm start                 # http://localhost:8080
npm run seed              # rebuilds the in-memory data, safe to run again
```

- `GET /health`
- `GET /docs` (Swagger UI) and `GET /docs.json`
- Everything else lives under `API_PREFIX` (default `/api`).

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

The API keeps its store in memory, so a restart empties it. To rebuild four
merchant restaurants with their own accounts, categories, menus and uploaded
photos on a running API:

The API seeds itself at boot: when the store is empty it creates the four demo
merchants from `src/seed/merchants.js`, so an idle restart never leaves the site
blank. To force a re-seed on a running API:

```bash
MADAR_ADMIN_KEY=<admin key> python3 backend/scripts/seed-merchants.py
```

That script calls `POST /api/admin/seed`, which runs the same seeder, so the
two can never drift. It registers Trattoria Napoli, Shawarma & Grill House,
Crispy Chicken Co. and Sweet & Sip (password `strongpass123`) with their own
categories, menus and images from `public/images/dishes`. Re-running is safe:
existing accounts are reused and duplicate categories or dishes are skipped.
