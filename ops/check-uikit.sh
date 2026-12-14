#!/bin/sh
# PHI LOOP coverage check: UI Kit press feedback + events block in built CSS.
# usage: ops/check-uikit.sh [dist-dir]   (default: dist)
# Exit 1 if any required rule is missing. No network, no secrets.
set -eu

dist=${1:-dist}
fail=0
check() {
  if grep -rq -- "$2" "$dist" --include='*.css' 2>/dev/null; then
    echo "PASS $1"
  else
    echo "FAIL $1 (missing: $2)"
    fail=1
  fi
}

check "btn-animated class"          ".btn-animated"
check "btn-animated press"          ".btn-animated:active"
check "svc-tap press"               ".svc-tap:active"
check "card transition"             "transition: transform"
check "tap highlight off"           "-webkit-tap-highlight-color"
check "events empty state"          "uikit-events-empty"
check "events error state"          "uikit-events-error"
check "event row"                   "uikit-event-row"
check "secret badge dark"           "badge-secret"
check "tg theme bg token"           "--tg-theme-bg-color"
check "tg theme text token"         "--tg-theme-text-color"
check "reduced motion guard"        "prefers-reduced-motion"

if [ "$fail" -eq 0 ]; then
  echo "check-uikit: ALL PASS"
else
  echo "check-uikit: FAILURES above"
fi
exit "$fail"
