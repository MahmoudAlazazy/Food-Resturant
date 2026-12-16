# Madar POS owner dashboard

The Pages build uses `lib/main_pos.dart`; the Render shopper build keeps using `lib/main.dart`.

- Run `flutter run -d chrome -t lib/main_pos.dart` for development.
- Run `scripts/build_pos_pages.sh` for GitHub Pages, then publish `build/web` at the root of `gh-pages`. The browser uses hash routes so a reload under `/Food-Resturant/` works without rewrites.
- Guest mode reads the existing public catalog. The restaurant administrator password is validated by the existing admin API and kept in the current browser tab's session storage; sign out to clear it explicitly. Never pass it at build time or commit it.
- Add, edit, activate/deactivate and delete products use the existing protected dish endpoints. The image field accepts HTTPS URLs; binary upload needs a separately approved deployment and storage.
- Categories browse and manage catalog categories. Image URLs, description and active state require the optional category metadata API update; they are visibly unavailable until it is deployed. The menu uses a drawer on narrow screens. The remaining sidebar routes keep explicit placeholders while their design references and, where needed, the admin activity API deployment are pending. The catalog is still in memory on Render and editing it does not provide restart durability. New products can appear in the public catalog list; the existing restaurant detail endpoint separately reads its stored menu IDs and is outside this change.
- The layout follows the reference; the real catalog, food photos, EGP pricing, product counts, guest/admin badge and absence of a live orders count differ from the reference.

The protected activity endpoints are documented in `backend/src/docs/openapi.js` and covered by `backend/test/adminOrders.test.js`. Orders use a distinct admin ID because the shopper order number can repeat across accounts. The feature is currently project-wide under the existing global key, not multi-tenant owner authorization. Deploying the backend resets the current in-memory store.
