#!/usr/bin/env bash
# Build the restaurant POS (pos/) for GitHub Pages. The customer app lives in app/.
set -euo pipefail
cd "$(dirname "$0")/../pos"
flutter pub get
stamp="build $(git rev-parse --short HEAD) $(date -u +%H:%MZ)"
flutter build web --release --no-wasm-dry-run \
  --base-href /Food-Resturant/ \
  --dart-define=API_BASE_URL=https://madar-food-api.onrender.com/api \
  --dart-define=BUILD_STAMP="$stamp"
echo "built $stamp"
sed -i 's/<title>madar_pos<\/title>/<title>Madar POS<\/title>/; s/<title>madar_food<\/title>/<title>Madar POS<\/title>/; /<link rel="manifest"/d' build/web/index.html
rm -f build/web/.last_build_id
touch build/web/.nojekyll
