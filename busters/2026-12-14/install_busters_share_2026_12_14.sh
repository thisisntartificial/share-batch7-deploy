#!/bin/bash
# Installer fetches webps from same folder once they are present.
# If webps missing, use install_busters_embedded via dock after phone-free server3 put.
set -euo pipefail
ROOT=/var/www/bustersflooring.com
BUILD=$ROOT/frontend/build/img/share
PUBLIC=$ROOT/frontend/public/img/share
mkdir -p "$BUILD" "$PUBLIC" "$ROOT/img/share"
BASE="${1:-https://raw.githubusercontent.com/thisisntartificial/share-batch7-deploy/main/busters/2026-12-14}"
cd /tmp
rm -rf busters-share-in && mkdir busters-share-in && cd busters-share-in
for f in home.webp vinyl-plank.webp laminate.webp tile.webp carpet-tiles.webp engineered-wood.webp freight.webp return-policy.webp daltile.webp happy-feet.webp homelike.webp united-weavers.webp; do
  curl -fsSL "$BASE/$f" -o "$f"
done
for f in *.webp; do
  cp -f "$f" "$BUILD/$f"
  cp -f "$f" "$PUBLIC/$f"
  cp -f "$f" "$ROOT/img/share/$f"
  chmod 644 "$BUILD/$f" "$PUBLIC/$f" "$ROOT/img/share/$f"
done
echo files_installed
ls -la $BUILD/home.webp $BUILD/vinyl-plank.webp
