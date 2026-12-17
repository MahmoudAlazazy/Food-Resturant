#!/usr/bin/env bash
# Build the restaurant POS and publish it to gh-pages.
#
# The site at that branch is shared: the POS owns the root, and the owner panel
# lives at /admin. This script only replaces the files the POS build produces,
# so every other folder at the site root (starting with /admin) is left exactly
# as it was.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
branch="gh-pages"
work="$(mktemp -d)"

cleanup() {
  git -C "$root" worktree remove --force "$work" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

"$root/scripts/build_pos_pages.sh"

# Files the POS build owns at the site root. Everything else is somebody else's.
owned=(
  assets
  canvaskit
  favicon.png
  flutter.js
  flutter.js.map
  flutter_bootstrap.js
  flutter_service_worker.js
  icons
  index.html
  main.dart.js
  manifest.json
  version.json
  .last_build_id
)

git -C "$root" fetch -q origin "$branch"
git -C "$root" worktree add -q --detach "$work" FETCH_HEAD

cd "$work"
for entry in "${owned[@]}"; do
  rm -rf "./$entry"
done
cp -r "$root/pos/build/web/." .
sed -i 's|<title>madar_pos</title>|<title>Madar POS</title>|; /<link rel="manifest"/d' index.html
rm -f .last_build_id
touch .nojekyll

# The owner panel must still be there before anything is pushed.
if [ ! -f admin/index.html ]; then
  echo "refusing to publish: /admin is missing from $branch" >&2
  exit 1
fi

git add -A
if git diff --cached --quiet; then
  echo "nothing to publish"
  exit 0
fi
git -c user.email=agent@madar.food -c user.name="madar agent" \
  commit -q -m "deploy(pos): ${1:-publish the POS build}"

if [ -n "${GH_TOKEN_FILE:-}" ] && [ -f "$GH_TOKEN_FILE" ]; then
  git -c credential.helper='!f() { echo username=x-access-token; echo "password=$(cat '"$GH_TOKEN_FILE"')"; }; f' \
    push -q origin "HEAD:$branch"
  echo "published to $branch with /admin intact"
else
  echo "committed on $branch locally; set GH_TOKEN_FILE to push"
fi
