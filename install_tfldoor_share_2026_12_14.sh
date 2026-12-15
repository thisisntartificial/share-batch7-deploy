#!/bin/bash
# TFL Door share cards 2026-12-14 — title + logo bottom-right; no shared fallbacks on these pages
set -euo pipefail
DOC=/var/www/WoodLanding
BASE="${1:-https://raw.githubusercontent.com/thisisntartificial/share-batch7-deploy/main/tfldoor/2026-12-14}"
mkdir -p "$DOC/img/share" "$DOC/blog/img/share"

# critical money page (meta already points here; was 404)
curl -fsSL "$BASE/quote.webp" -o "$DOC/img/share/quote.webp"
chmod 644 "$DOC/img/share/quote.webp"
chown www-data:www-data "$DOC/img/share/quote.webp" 2>/dev/null || chown tfldoorusr:www-data "$DOC/img/share/quote.webp" 2>/dev/null || true

# unique content cards
for f in \
  tfl-vs-melamine-card.webp tfl-vs-melamine-card.jpg \
  how-to-tell-tfl-from-melamine-card.webp how-to-tell-tfl-from-melamine-card.jpg \
  comparing-door-materials-card.webp comparing-door-materials-card.jpg \
  shaker-cabinet-doors-card.webp shaker-cabinet-doors-card.jpg \
  small-orders-card.webp small-orders-card.jpg \
  contact-card.webp contact-card.jpg
do
  curl -fsSL "$BASE/$f" -o "$DOC/blog/img/share/$f"
  chmod 644 "$DOC/blog/img/share/$f"
  chown www-data:www-data "$DOC/blog/img/share/$f" 2>/dev/null || chown tfldoorusr:www-data "$DOC/blog/img/share/$f" 2>/dev/null || true
done

python3 - <<'PY'
from pathlib import Path
import re, shutil, time
DOC = Path('/var/www/WoodLanding')
backup = Path(f'/root/site-backups/tfldoor-share-meta-{time.strftime("%Y%m%d%H%M%S")}')
backup.mkdir(parents=True, exist_ok=True)

# page path slug -> new og URL
patches = {
    'tfl-vs-melamine': 'https://www.tfldoor.com/blog/img/share/tfl-vs-melamine-card.webp',
    'how-to-tell-tfl-from-melamine': 'https://www.tfldoor.com/blog/img/share/how-to-tell-tfl-from-melamine-card.webp',
    'comparing-door-materials': 'https://www.tfldoor.com/blog/img/share/comparing-door-materials-card.webp',
    'shaker-cabinet-doors': 'https://www.tfldoor.com/blog/img/share/shaker-cabinet-doors-card.webp',
    'small-orders': 'https://www.tfldoor.com/blog/img/share/small-orders-card.webp',
    'contact': 'https://www.tfldoor.com/blog/img/share/contact-card.webp',
}

def find_page(slug):
    cands = [
        DOC / f'{slug}.html',
        DOC / slug,
        DOC / slug / 'index.html',
        DOC / 'blog' / f'{slug}.html',
    ]
    for c in cands:
        if c.is_file():
            return c
    # extensionless files
    for p in DOC.iterdir():
        if p.is_file() and p.name == slug:
            return p
    return None

og_re = re.compile(r'(property=["\']og:image["\']\s+content=["\'])([^"\']+)(["\'])', re.I)
og_re2 = re.compile(r'(content=["\'])([^"\']+)(["\']\s+property=["\']og:image["\'])', re.I)
tw_re = re.compile(r'(name=["\']twitter:image["\']\s+content=["\'])([^"\']+)(["\'])', re.I)
tw_re2 = re.compile(r'(content=["\'])([^"\']+)(["\']\s+name=["\']twitter:image["\'])', re.I)

for slug, url in patches.items():
    path = find_page(slug)
    if not path:
        print('MISSING page for', slug)
        continue
    raw = path.read_text(encoding='utf-8', errors='replace')
    shutil.copy2(path, backup / path.name)
    new = raw
    if og_re.search(new):
        new = og_re.sub(rf'\\1{url}\\3', new, count=1)
    elif og_re2.search(new):
        new = og_re2.sub(rf'\\1{url}\\3', new, count=1)
    if tw_re.search(new):
        new = tw_re.sub(rf'\\1{url}\\3', new, count=1)
    elif tw_re2.search(new):
        new = tw_re2.sub(rf'\\1{url}\\3', new, count=1)
    if new != raw:
        path.write_text(new, encoding='utf-8')
        print('PATCHED', path, '->', url)
    else:
        print('NO META CHANGE', path)

print('quote file:', (DOC/'img/share/quote.webp').stat().st_size if (DOC/'img/share/quote.webp').exists() else 'MISSING')
print('backup', backup)
PY

echo 'VERIFY'
ls -la "$DOC/img/share/quote.webp" "$DOC/blog/img/share/"*-card.webp 2>/dev/null | head -20
curl -sI -H 'Cache-Control: no-cache' https://www.tfldoor.com/img/share/quote.webp | head -5
echo DONE
