#!/bin/sh
# PHI LOOP deploy wrapper: back up the live index.html BEFORE rsync so
# prune-dist.sh --keep-index always has a rollback reference window.
# Usage: ops/deploy-dist.sh [dist-dir]   (default: dist)
# Steps: backup prev index -> rsync (NO --delete) -> verify live JS == local JS.
set -eu

dist=${1:-dist}
host=root@130.17.9.230
remote_dist=/opt/good-time-agency/dist

[ -f "$dist/index.html" ] || { echo "no index.html in $dist — trunk build first" >&2; exit 1; }

ssh -J symbiotic-team2 -o BatchMode=yes "$host" \
  "cp $remote_dist/index.html /opt/good-time-agency/.prev-index.html"
echo "prev index backed up -> /opt/good-time-agency/.prev-index.html"

rsync -av -e 'ssh -o ProxyJump=symbiotic-team2 -o BatchMode=yes' \
  "$dist"/ "$host:$remote_dist/"

# Precompressed siblings for the CURRENT build's hashed assets (Caddy
# file_server precompressed serves .br/.gz statically — zero per-request CPU).
ssh -J symbiotic-team2 -o BatchMode=yes "$host" \
  'cd /opt/good-time-agency/dist && for a in $(grep -oE "[A-Za-z0-9._/-]+-[a-f0-9]{8,}(_bg)?\.(js|wasm|css)" index.html | sed "s|.*/||" | sort -u); do [ -f "$a" ] || continue; [ -f "$a.br" ] || brotli -q 11 -kf "$a"; [ -f "$a.gz" ] || gzip -kf "$a"; done; echo compressed-current-assets'

# PHI LOOP #70 follow-up: compressed siblings for the SHELL too. Caddy serves
# `file_server { precompressed br zstd gzip }` — a stale index.html.br (or
# sw.js.br) left over from an old build is handed to EVERY br-capable client
# instead of the fresh document, which is exactly how a Dec-11 build stayed
# live on Dec-16 while `curl` (no Accept-Encoding) looked perfectly deployed.
# Regenerate the shell siblings on every deploy, before the hash-tagged assets.
ssh -J symbiotic-team2 -o BatchMode=yes "$host" \
  'cd /opt/good-time-agency/dist && for f in index.html sw.js; do brotli -q 11 -kf "$f"; gzip -kf "$f"; done; echo compressed-shell'

# PHI LOOP #70 follow-up: per-build service-worker cache name — FIRST, before
# any compression step (a stale sw.js.br from the previous tag is exactly the
# class of bug this block exists to kill). A constant CACHE name kept one
# cache forever, and the SW's cache-first branch served hashed assets of
# builds long gone — clients stayed on stale wasm (the 9c8c911c instance)
# even after a fresh deploy. The regex also matches the previous
# v3-<oldhash> tag, so repeated deploys never stack tags.
build_tag=$(grep -oE 'good-time-agency-[a-f0-9]+(_bg)?\.wasm' "$dist/index.html" | head -1 | grep -oE '[a-f0-9]{16}')
[ -n "$build_tag" ] || { echo "no wasm hash in $dist/index.html — cannot tag SW cache" >&2; exit 1; }
ssh -J symbiotic-team2 -o BatchMode=yes "$host" \
  "cd $remote_dist && sed -i \"s|const CACHE = 'woody-pwa-v3[^']*'|const CACHE = 'woody-pwa-v3-${build_tag}'|\" sw.js && grep -o \"const CACHE = '[^']*'\" sw.js"
echo "sw cache tagged with build $build_tag"

# PHI LOOP #70 follow-up: compressed siblings for the SHELL too. Caddy serves
# `file_server { precompressed br zstd gzip }` — a stale index.html.br (or
# sw.js.br) left over from an old build is handed to EVERY br-capable client
# instead of the fresh document, which is exactly how a Dec-11 build stayed
# live on Dec-16 while `curl` (no Accept-Encoding) looked perfectly deployed.
# Runs AFTER the SW tag rewrite above so the compressed sw.js is the tagged one.
ssh -J symbiotic-team2 -o BatchMode=yes "$host" \
  'cd /opt/good-time-agency/dist && for f in index.html sw.js; do brotli -q 11 -kf "$f"; gzip -kf "$f"; done; echo compressed-shell'

live_js=$(curl -sk -m 15 https://good-time-agency-130-17-9-230.sslip.io/ \
  | grep -oE 'good-time-agency-[a-f0-9]+\.js' | head -1)
local_js=$(grep -oE 'good-time-agency-[a-f0-9]+\.js' "$dist/index.html" | head -1)
echo "live js=$live_js local js=$local_js"
if [ "$live_js" != "$local_js" ] || [ -z "$live_js" ]; then
  echo "MISMATCH: live index does not reference the local build — deploy did not take" >&2
  exit 1
fi
echo "deploy-dist: OK ($local_js)"
