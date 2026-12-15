#!/bin/sh
# PHI LOOP pre-merge gate: backend check + frontend build + uikit checks
# (local dist + served prod URL) + local prune dry-run. One command, summary
# at the end, exit nonzero if any step fails.
# Usage: ops/check-all.sh [--skip-trunk] [--no-url]
set -u

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$here"
export PATH="$HOME/.cargo/bin:$PATH"   # rustup cargo (Homebrew cargo lacks wasm32 target)

skip_trunk=0
no_url=0
for a in "$@"; do
  case "$a" in
    --skip-trunk) skip_trunk=1 ;;
    --no-url) no_url=1 ;;
    *) echo "unknown arg: $a" >&2; exit 2 ;;
  esac
done

fail=0
step() {
  name=$1; shift
  echo "=== $name"
  log=$(mktemp)
  if "$@" >"$log" 2>&1; then
    tail -2 "$log"
    echo "PASS $name"
  else
    tail -5 "$log"
    echo "FAIL $name"
    fail=1
  fi
  rm -f "$log"
}

step "cargo check backend" cargo check --features backend

if [ "$skip_trunk" -eq 0 ]; then
  mkdir -p assets
  step "trunk build release" trunk build --release
fi

step "check-uikit dist" sh ops/check-uikit.sh dist

if [ "$no_url" -eq 0 ]; then
  step "check-uikit URL (prod)" sh ops/check-uikit.sh https://good-time-agency-130-17-9-230.sslip.io
fi

step "prune dry-run local dist" sh ops/prune-dist.sh dist

if [ "$fail" -eq 0 ]; then
  echo "check-all: ALL PASS"
else
  echo "check-all: FAILURES above"
fi
exit "$fail"
