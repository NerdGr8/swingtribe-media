#!/usr/bin/env bash
# Builds one of the two Cloudflare Pages sites from this repo into dist/.
# Cloudflare runs it on every push to main (build command
# `bash scripts/build-site.sh <site>`, output directory `dist`).
#
#   media    https://media.swingtribe.app, OPEN to everyone. Only what golfers
#            and sent emails load: help guide media, the weekly email images,
#            the per-PR screenshots and index.json, and the golf day pack that
#            play.swingtribe.app/golfday reads. Nothing here may need a sign-in.
#   artwork  https://artwork.swingtribe.app, behind Cloudflare Access (email
#            code, allow list). Every board in banners/ served at the root, as
#            GitHub Pages used to, plus everything the media site carries.
#
# Paths match the old GitHub Pages layout (banners/ at the root, help/ beside
# it), so a link only changes its host.
set -euo pipefail
site="${1:?usage: build-site.sh media|artwork}"
rm -rf dist && mkdir -p dist

copy_public() {
  cp -r help common dist/
  cp -r pr-* dist/ 2>/dev/null || true
  cp index.json dist/
  mkdir -p dist/golfday && cp -r banners/golfday/. dist/golfday/
}

case "$site" in
  media)
    copy_public
    printf '/*\n  Access-Control-Allow-Origin: *\n  Cache-Control: public, max-age=3600\n' > dist/_headers
    printf '<!doctype html><meta charset="utf-8"><meta name="robots" content="noindex"><meta http-equiv="refresh" content="0;url=https://swingtribe.app"><title>SwingTribe media</title>\n' > dist/index.html
    ;;
  artwork)
    cp -r banners/. dist/
    copy_public
    printf '/*\n  X-Robots-Tag: noindex, nofollow\n  Referrer-Policy: no-referrer\n' > dist/_headers
    ;;
  *) echo "unknown site: $site" >&2; exit 1 ;;
esac

# Cloudflare Pages refuses any file over 25 MiB, and refuses it at deploy time
# after the build has passed, so fail here where the log says which one.
big=$(find dist -type f -size +25M)
if [ -n "$big" ]; then echo "Over Cloudflare's 25 MiB limit:" >&2; echo "$big" >&2; exit 1; fi
echo "$site: $(find dist -type f | wc -l) files, $(du -sh dist | cut -f1)"
