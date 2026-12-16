#!/usr/bin/env bash
# Build only the owner dashboard. The Render shopper build still uses main.dart.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get
flutter build web --release --no-wasm-dry-run \
  --target lib/main_pos.dart --base-href /Food-Resturant/ \
  --dart-define=API_BASE_URL=https://madar-food-api.onrender.com/api
sed -i 's/<title>madar_food<\/title>/<title>Madar POS<\/title>/; s/A new Flutter project\./Madar POS product management dashboard./; /<link rel="manifest"/d' build/web/index.html
rm -f build/web/.last_build_id
touch build/web/.nojekyll
