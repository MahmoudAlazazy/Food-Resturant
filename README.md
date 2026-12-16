# Madar Food

A food delivery app UI built with Flutter, matching the nine reference screens of
the Madar Food design: onboarding, home, explore, restaurants list, restaurant
detail, product detail, orders, order delivered and profile.

All content is local. There is no backend and no network call.

## Running

```bash
flutter pub get
flutter run -d chrome        # or any device
flutter analyze              # must stay clean
```

## Screens and routes

| Screen | Route | Source |
| --- | --- | --- |
| Get started | `/` | `features/onboarding` |
| Home | `/main` | `features/home` |
| Explore | `/main/explore` | `features/explore` |
| Favorites | `/main/favorites` | `features/favorites` |
| Cart | `/main/cart` | `features/cart` |
| Profile | `/main/profile` | `features/profile` |
| Restaurants list | `/restaurants` | `features/restaurants` |
| Restaurant detail | `/restaurant` | `features/restaurants` |
| Product detail | `/product` | `features/product` |
| Your Orders | `/orders` | `features/orders` |
| Order Delivered | `/order-delivered` | `features/orders` |

## Architecture

Feature first, three layers per feature:

```
lib/
  app.dart                     MaterialApp + theme + router
  main.dart                    ProviderScope + runApp
  core/
    constants/                 copy (app_strings), bundled images (app_assets)
    di/                        repository providers (composition root)
    errors/                    AppFailure hierarchy
    formatting/                money and count formatters
    routing/                   route names and the onGenerateRoute table
    theme/                     colours, type scale, spacing, radii, ThemeData
    widgets/                   shared presentational widgets
  features/<feature>/
    domain/                    entities, repository interfaces, use cases
    data/                      local data source and repository implementation
    presentation/
      pages/                   one widget per screen
      state/                   Riverpod providers
      widgets/                 widgets private to the feature
```

Rules applied:

- `domain` imports nothing from Flutter or the data layer. Icons are modelled as
  enums (`CategoryIcon`, `ProfileEntryIcon`) and mapped to Material icons in the
  presentation layer.
- `data` implements the repository interfaces and is the only layer that knows
  where content comes from. Replacing `LocalCatalogRepository` with an HTTP
  implementation needs no change above it.
- `presentation` holds widgets and state only. Business rules such as which
  filter returns which restaurants live in the data layer; price formatting lives
  in `core/formatting`.
- One state solution everywhere: Riverpod. Repositories and use cases are
  `Provider`s, screens read `FutureProvider`s, and user choices are `Notifier`s
  (`RestaurantFilterNotifier`, `OrdersTabNotifier`, `CartNotifier`,
  `FavoritesNotifier`, `SelectedCategoryNotifier`).
- Every colour, font size, radius and spacing value comes from `core/theme`; no
  hex value appears in a screen.
- Widgets are split by responsibility; no file is a god widget and no screen
  builds a 300 line tree.
