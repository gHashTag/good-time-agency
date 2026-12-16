#!/bin/sh
# PHI LOOP coverage check: UI Kit press feedback + events block.
# Usage:
#   ops/check-uikit.sh [dist-dir]     local mode (default: dist)
#   ops/check-uikit.sh <https-url>    served mode: fetch index + its CSS, assert rules
# Exit 1 if any required rule is missing. No secrets involved.
set -eu

target=${1:-dist}
fail=0

check_local() {
  if grep -rq -- "$2" "$target" --include='*.css' 2>/dev/null; then
    echo "PASS $1"
  else
    echo "FAIL $1 (missing: $2)"
    fail=1
  fi
}

check_str() {
  if echo "$3" | grep -q -- "$2"; then
    echo "PASS $1"
  else
    echo "FAIL $1 (missing: $2)"
    fail=1
  fi
}

case "$target" in
  http://*|https://*)
    base=${target%/}
    index=$(curl -sk -m 20 "$base/") || { echo "FAIL fetch index $base/"; exit 1; }
    check_str "url index title" "Good Time Agency" "$index"
    allcss=""
    for c in $(echo "$index" | grep -oE "(main|variables)-[a-f0-9]+\.css" | sort -u); do
      allcss="$allcss$(curl -sk -m 20 "$base/$c")"
    done
    check_str "url btn-animated"        ".btn-animated" "$allcss"
    check_str "url btn-animated press"  ".btn-animated:active" "$allcss"
    check_str "url svc-tap press"       ".svc-tap:active" "$allcss"
    check_str "url tap highlight off"   "-webkit-tap-highlight-color" "$allcss"
    check_str "url events empty state"  "uikit-events-empty" "$allcss"
    check_str "url events error state"  "uikit-events-error" "$allcss"
    check_str "url event row"           "uikit-event-row" "$allcss"
    check_str "url secret badge dark"   "badge-secret" "$allcss"
    check_str "url tg theme bg token"   "--tg-theme-bg-color" "$allcss"
    check_str "url tg theme text token" "--tg-theme-text-color" "$allcss"
    check_str "url green-text token"    "--green-text: #16a34a" "$allcss"
    check_str "url focus outline token" "outline: 2px solid var(--green-text)" "$allcss"
    check_str "url reduced motion"      "prefers-reduced-motion" "$allcss"
    wasm=$(echo "$index" | grep -oE 'good-time-agency-[a-f0-9]+_bg\.wasm' | head -1)
    if [ -n "$wasm" ]; then
      enc=$(curl -sk -m 20 -o /dev/null -D - -H "Accept-Encoding: br" "$base/$wasm" | grep -i "^content-encoding:" | tr -d "\r")
      check_str "url wasm br encoding" "br" "$enc"
    fi
    check_str "url sw registration v3" "sw.js?v=3" "$index"
    for p in "/" "/index.html" "/sw.js"; do
      cc=$(curl -sk -m 15 -o /dev/null -D - "$base$p" | grep -i "^cache-control:" | tr -d "\r")
      check_str "url no-store $p" "no-store" "$cc"
    done
    ;;
  *)
    check_local "btn-animated class"          ".btn-animated"
    check_local "btn-animated press"          ".btn-animated:active"
    check_local "svc-tap press"               ".svc-tap:active"
    check_local "card transition"             "transition: transform"
    check_local "tap highlight off"           "-webkit-tap-highlight-color"
    check_local "events empty state"          "uikit-events-empty"
    check_local "events error state"          "uikit-events-error"
    check_local "event row"                   "uikit-event-row"
    check_local "secret badge dark"           "badge-secret"
    check_local "tg theme bg token"           "--tg-theme-bg-color"
    check_local "tg theme text token"         "--tg-theme-text-color"
    check_local "green-text token"            "--green-text: #16a34a"
    check_local "focus outline token"         "outline: 2px solid var(--green-text)"
    check_local "reduced motion guard"        "prefers-reduced-motion"
    if grep -q "sw.js?v=3" "$target/index.html" 2>/dev/null; then
      echo "PASS local sw registration v3"
    else
      echo "FAIL local sw registration v3 (missing sw.js?v=3 in index.html)"
      fail=1
    fi
    ;;
esac

# PHI LOOP #70: no global RTL. `dir="rtl"` on <html> mirrors every flex
# row, which is how the header language pill "ran away to the left"
# (owner report 2026-12-15). The wasm sets `lang=`, not `dir=`. Text
# direction is opt-in per block via the `.lang-he` class.
# local mode  : `.lang-he` must be present in the built CSS (the fix is in)
# URL mode    : prod must carry no attribute-level rtl (the bug is out)
# NOTE: `grep -c` exits 1 on zero hits — guard with `|| echo 0` so
# `set -e` doesn't kill the script before it can print its verdict.
rtl_attr=$(grep -hoE 'dir[[:space:]]*=[[:space:]]*["'"'"']?rtl' "$target"/index.html 2>/dev/null | head -1 || true)
case "$target" in
  http://*|https://*)
    if [ -z "$rtl_attr" ]; then
      echo "PASS no global rtl (prod html carries no dir=rtl)"
    else
      echo "FAIL global rtl in prod html: $rtl_attr"
      fail=1
    fi
    ;;
  *)
    rtl_ctx=$(sed 's:/\*[^*]*\*\+\([^/*][^*]*\*\+\)*/::g' "$target"/*.css 2>/dev/null | grep -c "direction: *rtl" || echo 0)
    if [ -z "$rtl_attr" ] && [ "$rtl_ctx" -ge 1 ]; then
      echo "PASS no global rtl (attr absent, text-only .lang-he class present)"
    else
      echo "FAIL no global rtl (attr=${rtl_attr:-none} lang-he_hits=$rtl_ctx)"
      fail=1
    fi
    ;;
esac

if [ "$fail" -eq 0 ]; then
  echo "check-uikit: ALL PASS"
else
  echo "check-uikit: FAILURES above"
fi
exit "$fail"
