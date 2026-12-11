#!/usr/bin/env bash
# Builds the web game + static site and publishes it to the gh-pages branch.
#   ./tool/deploy_pages.sh            build and push
#   ./tool/deploy_pages.sh --no-push  only assemble build/pages/
# Served at https://sameer348.github.io/SNAKE-ARENA/
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=build/pages
# --no-web-resources-cdn: CanvasKit is served from this site, not a CDN.
flutter build web --release --base-href /SNAKE-ARENA/play/ --no-web-resources-cdn
rm -rf "$OUT" && mkdir -p "$OUT"
cp -R site/. "$OUT/"
cp -R build/web "$OUT/play"
touch "$OUT/.nojekyll"
[[ "${1:-}" == "--no-push" ]] && { echo "Assembled $OUT"; exit 0; }
REMOTE=$(git remote get-url origin)
cd "$OUT"
git init -q -b gh-pages
git add -A
git commit -q -m "Deploy site and web game ($(date -u +%Y-%m-%dT%H:%MZ))"
git push -q -f "$REMOTE" gh-pages
echo "Pushed to gh-pages"
