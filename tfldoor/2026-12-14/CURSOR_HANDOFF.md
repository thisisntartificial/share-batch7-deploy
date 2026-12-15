# Cursor handoff — TFL Door share cards (2026-12-14)

## Goal
Put the 7 unique 1200×630 WebP share cards on **www.tfldoor.com** (server1) and stop shared fallbacks on the non-shop money/content pages.

## Why Grok cannot finish alone
- server1 dock/file_put needs **phone Approve**
- Files are already on GitHub; live origin still missing them (quote.webp still CF 404 immutable)

## One command (server1)
```bash
curl -fsSL https://raw.githubusercontent.com/thisisntartificial/share-batch7-deploy/main/install_tfldoor_share_2026_12_14.sh | bash
```

Docroot hard-coded: `/var/www/WoodLanding` (NOT app.tfldoor.com).

## Files written
| Public path | Source |
|-------------|--------|
| `/img/share/quote.webp` | breadwinner FAIL fix |
| `/blog/img/share/tfl-vs-melamine-card.webp` (+ .jpg twin) | unique |
| `/blog/img/share/how-to-tell-tfl-from-melamine-card.webp` (+ .jpg) | unique |
| `/blog/img/share/comparing-door-materials-card.webp` (+ .jpg) | unique |
| `/blog/img/share/shaker-cabinet-doors-card.webp` (+ .jpg) | unique |
| `/blog/img/share/small-orders-card.webp` (+ .jpg) | unique |
| `/blog/img/share/contact-card.webp` (+ .jpg) | unique |

Installer also patches og:image / twitter:image on those 6 content pages to the unique `.webp` URLs. Quote meta already points at `/img/share/quote.webp`.

## Pack URLs
- Repo: https://github.com/thisisntartificial/share-batch7-deploy/tree/main/tfldoor/2026-12-14
- Installer: https://raw.githubusercontent.com/thisisntartificial/share-batch7-deploy/main/install_tfldoor_share_2026_12_14.sh

## After install — REQUIRED
1. **Purge Cloudflare** for at least:
   - `https://www.tfldoor.com/img/share/quote.webp`
   - (and the new blog webps if they ever 404'd before)
2. Verify origin (bypass cache):
```bash
curl -sI -H 'Cache-Control: no-cache' -A 'facebookexternalhit/1.1' \
  https://www.tfldoor.com/img/share/quote.webp | head -8
# expect HTTP/2 200 + image/webp
```
3. Verify meta:
```bash
for p in /quote /tfl-vs-melamine /contact; do
  echo "=== $p ==="
  curl -sL -A 'facebookexternalhit/1.1' "https://www.tfldoor.com$p" \
    | tr '>' '>\n' | grep -iE 'og:image|twitter:image' | head -4
done
```
4. Optional: re-run share scan / history on server3:
```bash
bash /opt/share-audit/run_scan.sh
# or
python3 /opt/share-audit/history_index.py
```

## Scope note
This is **only** the 7 critical non-shop cards. TFL shop still has ~117 FALLBACK product pages; other sites still have hundreds of FALLBACKs. Do not treat this as fleet-complete.

## Layout rule (Bobby)
Each card: **title once**, **TFL logo bottom-right only**, no shared default fallbacks on breadwinners.
