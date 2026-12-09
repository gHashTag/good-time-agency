#!/usr/bin/env bash
#
# verify-prod.sh — post-deploy verification for the Good Time Agency site.
#
# Checks, in order (any failure exits non-zero):
#   1. served index.html exists and references the SAME main JS asset as dist/index.html
#   2. served main JS/WASM bytes are identical (sha256) to the local dist ones
#   3. SPA routes return 200
#   4. API /api/ping returns JSON with status ok
#
# Usage: scripts/verify-prod.sh [BASE_URL] [DIST_DIR]
set -euo pipefail

BASE_URL="${1:-https://good-time-agency-130-17-9-230.sslip.io}"
DIST="${2:-dist}"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

# --- 1. served index vs dist index: same main JS asset name -------------------
LOCAL_JS=$(grep -o '/good-time-agency-[a-f0-9]\{16\}\.js' "$DIST/index.html" | head -1 | sed 's|^/||')
[ -n "$LOCAL_JS" ] || fail "cannot extract main JS asset from $DIST/index.html"
SERVED_INDEX=$(curl -fsS "$BASE_URL/") || fail "cannot fetch $BASE_URL/ (site down?)"
SERVED_JS=$(printf '%s' "$SERVED_INDEX" | grep -o '/good-time-agency-[a-f0-9]\{16\}\.js' | head -1 | sed 's|^/||')
[ -n "$SERVED_JS" ] || fail "served index.html has no recognizable main JS asset"
[ "$SERVED_JS" = "$LOCAL_JS" ] || fail "asset mismatch: server serves $SERVED_JS, dist has $LOCAL_JS (backend serving stale memory? restart the service)"
pass "served index references the new build asset: $SERVED_JS"

# --- 2. byte equality of the served JS and WASM vs dist -----------------------
for asset in "$SERVED_JS" "${SERVED_JS%.js}_bg.wasm"; do
  served_hash=$(curl -fsS "$BASE_URL/$asset" | shasum -a 256 | cut -d' ' -f1)
  local_hash=$(shasum -a 256 "$DIST/$asset" | cut -d' ' -f1)
  [ "$served_hash" = "$local_hash" ] || fail "sha256 mismatch for $asset: served=$served_hash local=$local_hash"
  pass "sha256 equal: $asset"
done

# --- 3. SPA routes respond 200 -------------------------------------------------
for route in /quests /events /profile /menu /orders; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL$route")
  [ "$code" = "200" ] || fail "route $route returned $code"
  pass "route $route -> 200"
done

# --- 4. API health --------------------------------------------------------------
ping=$(curl -fsS "$BASE_URL/api/ping")
printf '%s' "$ping" | grep -q '"status":"ok"' || fail "/api/ping unexpected body: $ping"
pass "API /api/ping -> $ping"

echo "VERIFY OK: served build matches dist, routes and API live — $BASE_URL"
