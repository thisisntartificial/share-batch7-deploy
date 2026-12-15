# Busters Flooring share cards — 2026-12-14 critical money pages

## TFL Door critical: DONE (all 7 live 200)
## Next money site: bustersflooring.com (85 FALLBACK)

### Critical unique cards (this pack)
| Page | File |
|------|------|
| / | home.webp (fixed 1200x630) |
| /products/category/vinyl-plank | vinyl-plank.webp |
| /products/category/laminate | laminate.webp |
| /products/category/tile | tile.webp |
| /products/category/carpet-tiles | carpet-tiles.webp |
| /products/category/engineered-wood | engineered-wood.webp |
| /freight | freight.webp |
| /return-policy | return-policy.webp |
| /brands/daltile | daltile.webp |
| /brands/happy-feet | happy-feet.webp |
| /brands/homelike | homelike.webp |
| /brands/united-weavers | united-weavers.webp |

Layout: title once + Buster's logo bottom-right (match contact card style).

### Install (server3, no phone)
```bash
curl -fsSL https://raw.githubusercontent.com/thisisntartificial/share-batch7-deploy/main/install_busters_share_2026_12_14.sh | bash
```

Writes to frontend/build/img/share + public + patches prerendered HTML.

Still remaining after this: ~70 collection FALLBACK pages sharing logo.png.
