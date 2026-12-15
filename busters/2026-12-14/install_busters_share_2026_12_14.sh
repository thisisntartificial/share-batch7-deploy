#!/bin/bash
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
python3 - <<'PY2'
from pathlib import Path
import re, shutil, time
ROOT=Path('/var/www/bustersflooring.com/frontend/build')
backup=Path(f'/root/site-backups/busters-share-meta-{time.strftime("%Y%m%d%H%M%S")}')
backup.mkdir(parents=True, exist_ok=True)
patches={
  'products/category/vinyl-plank/index.html':'https://bustersflooring.com/img/share/vinyl-plank.webp',
  'products/category/laminate/index.html':'https://bustersflooring.com/img/share/laminate.webp',
  'products/category/tile/index.html':'https://bustersflooring.com/img/share/tile.webp',
  'products/category/carpet-tiles/index.html':'https://bustersflooring.com/img/share/carpet-tiles.webp',
  'products/category/engineered-wood/index.html':'https://bustersflooring.com/img/share/engineered-wood.webp',
  'freight/index.html':'https://bustersflooring.com/img/share/freight.webp',
  'return-policy/index.html':'https://bustersflooring.com/img/share/return-policy.webp',
  'brands/daltile/index.html':'https://bustersflooring.com/img/share/daltile.webp',
  'brands/happy-feet/index.html':'https://bustersflooring.com/img/share/happy-feet.webp',
  'brands/homelike/index.html':'https://bustersflooring.com/img/share/homelike.webp',
  'brands/united-weavers/index.html':'https://bustersflooring.com/img/share/united-weavers.webp',
  'index.html':'https://bustersflooring.com/img/share/home.webp',
}
og_re=re.compile(r'(property=["\']og:image["\']\s+content=["\'])([^"\']+)(["\'])', re.I)
og_re2=re.compile(r'(content=["\'])([^"\']+)(["\']\s+property=["\']og:image["\'])', re.I)
tw_re=re.compile(r'((?:name|property)=["\']twitter:image["\']\s+content=["\'])([^"\']+)(["\'])', re.I)
tw_re2=re.compile(r'(content=["\'])([^"\']+)(["\']\s+(?:name|property)=["\']twitter:image["\'])', re.I)
for rel,url in patches.items():
    path=ROOT/rel
    if not path.is_file():
        print('MISSING', path); continue
    raw=path.read_text(encoding='utf-8', errors='replace')
    shutil.copy2(path, backup/(rel.replace('/','__')))
    new=raw
    if og_re.search(new):
        new=og_re.sub(lambda m: m.group(1)+url+m.group(3), new)
    elif og_re2.search(new):
        new=og_re2.sub(lambda m: m.group(1)+url+m.group(3), new)
    else:
        inj=f'<meta property="og:image" content="{url}"/><meta property="og:image:width" content="1200"/><meta property="og:image:height" content="630"/><meta name="twitter:image" content="{url}"/>'
        if '</head>' in new:
            new=new.replace('</head>', inj+'</head>', 1)
            print('INJECTED', rel)
    if tw_re.search(new):
        new=tw_re.sub(lambda m: m.group(1)+url+m.group(3), new)
    elif tw_re2.search(new):
        new=tw_re2.sub(lambda m: m.group(1)+url+m.group(3), new)
    if new!=raw:
        path.write_text(new, encoding='utf-8')
        print('PATCHED', rel, '->', url)
    else:
        print('NOCHANGE', rel)
print('backup', backup)
PY2
python3 - <<'PY3'
from pathlib import Path
p=Path('/var/www/bustersflooring.com/frontend/src/pages/seo/seoCommon.js')
t=p.read_text()
if 'og:image' not in t:
    old='        <meta property="og:url" content={SITE + path} />\n      </Helmet>'
    new='        <meta property="og:url" content={SITE + path} />\n        {image ? <meta property="og:image" content={image} /> : null}\n        {image ? <meta property="og:image:width" content="1200" /> : null}\n        {image ? <meta property="og:image:height" content="630" /> : null}\n        {image ? <meta name="twitter:image" content={image} /> : null}\n      </Helmet>'
    if old in t:
        t=t.replace(old,new,1)
        t=t.replace('export function SeoPage({ path, title, description, ready, children }) {',
                    'export function SeoPage({ path, title, description, ready, children, image }) {',1)
        p.write_text(t)
        print('SeoPage image prop added')
    else:
        print('SeoPage pattern not found')
else:
    print('SeoPage already has og:image')
p=Path('/var/www/bustersflooring.com/frontend/src/pages/seo/BrandHub.js')
t=p.read_text()
if "img/share/' + brand.slug" not in t and 'img/share/" + brand.slug' not in t:
    needle="  return (\n    <SeoPage path={path} title={title} description={description} ready={overlay.settled}>"
    repl="  const image = 'https://bustersflooring.com/img/share/' + brand.slug + '.webp';\n  return (\n    <SeoPage path={path} title={title} description={description} ready={overlay.settled} image={image}>"
    if needle in t:
        p.write_text(t.replace(needle,repl,1))
        print('BrandHub image wired')
    else:
        print('BrandHub pattern not found')
else:
    print('BrandHub already wired')
PY3
echo VERIFY
ls -la $BUILD/{home,vinyl-plank,laminate,tile,carpet-tiles,engineered-wood,freight,return-policy,daltile,happy-feet,homelike,united-weavers}.webp
curl -sI -H 'Cache-Control: no-cache' https://bustersflooring.com/img/share/vinyl-plank.webp | head -5
echo DONE
