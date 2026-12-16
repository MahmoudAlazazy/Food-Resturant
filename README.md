# Madar Food

A food delivery app for Algiers: browse restaurants and dishes, build a cart, check out and follow your orders.
The Flutter client talks to a Node/Express API that serves the catalog, the cart, the orders and the account.

**Live app:** https://madar-food-app.onrender.com
**API:** https://madar-food-api.onrender.com
**API reference (Swagger UI):** https://madar-food-api.onrender.com/docs
**OpenAPI JSON:** https://madar-food-api.onrender.com/docs.json

> Both services run on Render's free plan, so the first request after a quiet period can take up to ~50 seconds. The app shows a loading state and a retry while that happens.

## Screens

Every screen below is a capture of the deployed app at 390x844 (2x).

| | | |
| --- | --- | --- |
| <img src="docs/screens/01-splash.png" width="220"><br>**Splash** | <img src="docs/screens/02-onboarding-1.png" width="220"><br>**Onboarding 1** | <img src="docs/screens/03-onboarding-2.png" width="220"><br>**Onboarding 2** |
| <img src="docs/screens/04-onboarding-3.png" width="220"><br>**Onboarding 3** | <img src="docs/screens/05-login.png" width="220"><br>**Sign in** | <img src="docs/screens/06-register.png" width="220"><br>**Create account** |
| <img src="docs/screens/07-success.png" width="220"><br>**Account created** | <img src="docs/screens/08-home.png" width="220"><br>**Home** | <img src="docs/screens/09-explore.png" width="220"><br>**Explore** |
| <img src="docs/screens/10-favorites.png" width="220"><br>**Favorites** | <img src="docs/screens/11-cart.png" width="220"><br>**Cart** | <img src="docs/screens/12-profile.png" width="220"><br>**Profile** |
| <img src="docs/screens/13-product-detail.png" width="220"><br>**Dish details** | <img src="docs/screens/14-restaurant-detail.png" width="220"><br>**Restaurant details** | |

## Features

- **Catalog from the API:** home feed, categories, exclusive offers, explore rows, restaurant menus and dish details.
- **Cart that survives a reload:** the cart lives on the server (`GET/PUT /me/cart`) and every change is written back; prices always come from the catalog.
- **Discounts in the model:** a dish carries `discountPercent` (0-100). One pricing function in the API applies it to the dish, its sizes, the cart, the totals and the order that gets stored.
- **Orders:** place an order, see active and past orders, open one order's receipt.
- **Favorites:** saved dishes and restaurants with filters.
- **Account:** profile, addresses, payment methods, help and settings.
- **Admin catalog API:** create, update and delete dishes, categories, restaurants and offers behind an `X-Admin-Key` header.
- **Prices in EGP** with the amounts kept exactly as the catalog holds them.

## Stack

| Layer | Technology |
| --- | --- |
| App | Flutter (Dart 3), Riverpod, Material 3, custom design tokens in `lib/core/theme` |
| API | Node 20, Express 4, layered as routes -> controllers -> services -> repositories |
| Data | In-memory store loaded from a deterministic seed (`backend/src/seed/data.js`); the repositories are the only place that touches it |
| Docs | OpenAPI 3.0 served by the API itself at `/docs` and `/docs.json` |

## Run it locally

### API

```bash
cd backend
cp .env.example .env          # set ADMIN_API_KEY, JWT_SECRET and DEMO_PASSWORD
npm install
npm start                     # http://localhost:8080
```

Health check: `curl http://localhost:8080/health`
Swagger UI: http://localhost:8080/docs

### App

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api
```

The API base URL is read from `--dart-define=API_BASE_URL` and defaults to `http://localhost:8080/api`, so no address is hard-coded in the app.

## Tests

```bash
flutter analyze
flutter test                  # widget, state and validator tests
cd backend && npm test        # DTO, service, error handler, images and admin tests
```

## Admin API

All admin routes live under `/api/admin` and require the key from `ADMIN_API_KEY` in the `X-Admin-Key` header. Without a configured key the routes stay closed (401).

```bash
curl -X PATCH https://madar-food-api.onrender.com/api/admin/dishes/margherita \
  -H "content-type: application/json" \
  -H "X-Admin-Key: $ADMIN_API_KEY" \
  -d '{"discountPercent": 20}'
```

| Resource | Endpoints |
| --- | --- |
| Dishes | `GET/POST /api/admin/dishes`, `PATCH/DELETE /api/admin/dishes/{id}` |
| Categories | `GET/POST /api/admin/categories`, `PATCH/DELETE /api/admin/categories/{id}` |
| Restaurants | `GET/POST /api/admin/restaurants`, `PATCH/DELETE /api/admin/restaurants/{id}` |
| Offers | `GET/POST /api/admin/offers`, `PATCH/DELETE /api/admin/offers/{id}` |

## Project layout

```
lib/
  core/            theme tokens, routing, network client, shared widgets
  features/        auth, onboarding, splash, home, explore, catalog, restaurants,
                   product, favorites, cart, checkout, orders, profile, account, main
backend/
  src/
    routes/        one file per resource, mounted under /api
    controllers/   request in, service call out
    services/      rules: pricing, carts, orders, admin writes
    repositories/  the only place that reads or writes the store
    dtos/          validation for every body and query
    domain/        pricing, the single place a discount is applied
    docs/          OpenAPI document and the Swagger page
  test/            node:test suites
docs/
  screens/         the captures used above
  deploy.md        how the two Render services are set up
  flow.md          the screen flow
```
