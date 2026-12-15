#!/bin/sh
# PHI LOOP: list (dry-run) or delete stale hashed dist assets.
# Candidates: top-level *-<hash>.js/.wasm/.css NOT referenced by the current
# index.html (plus optional --keep-index file for rollback window) AND older
# than --keep-days (default 7). Paired .gz/.br files follow their base file.
# Usage:
#   ops/prune-dist.sh [dist-dir] [--keep-days N] [--keep-index file] [--apply]
set -eu

dist=dist
keep_days=7
keep_index=""
mode=dry
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) mode=apply ;;
    --keep-days) shift; keep_days=${1:?--keep-days needs a number} ;;
    --keep-index) shift; keep_index=${1:?--keep-index needs a file} ;;
    --*) echo "unknown arg: $1" >&2; exit 2 ;;
    *) dist=$1 ;;
  esac
  shift
done

[ -f "$dist/index.html" ] || { echo "no index.html in $dist" >&2; exit 1; }

refs=$(mktemp)
trap 'rm -f "$refs"' EXIT
{
  cat "$dist/index.html"
  [ -n "$keep_index" ] && cat "$keep_index"
} | grep -oE '[A-Za-z0-9._/-]+-[a-f0-9]{8,}(_bg)?\.(js|wasm|css)' | sed 's|.*/||' | sort -u > "$refs"

now=$(date +%s)
max_age=$((keep_days * 86400))
count=0
bytes=0
shown=0
for f in "$dist"/*.js "$dist"/*.wasm "$dist"/*.css; do
  [ -e "$f" ] || continue
  base=$(basename "$f")
  case "$base" in
    *-[0-9a-f]*.js|*-[0-9a-f]*.wasm|*-[0-9a-f]*.css) ;;
    *) continue ;;
  esac
  if grep -qx "$base" "$refs"; then
    continue
  fi
  mt=$(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f")
  age=$((now - mt))
  [ "$age" -gt "$max_age" ] || continue
  size=$(stat -c %s "$f" 2>/dev/null || stat -f %z "$f")
  count=$((count + 1))
  bytes=$((bytes + size))
  pair=""
  for suf in .gz .br; do
    if [ -e "$f$suf" ]; then
      pair="$pair $f$suf"
    fi
  done
  if [ "$shown" -lt 20 ]; then
    echo "STALE $base $size$pair"
    shown=$((shown + 1))
  fi
  if [ "$mode" = apply ]; then
    rm -f "$f"$pair
  fi
done

echo "prune-dist mode=$mode keep_days=$keep_days stale_files=$count stale_bytes=$bytes"
if [ "$mode" = apply ]; then
  echo "APPLIED: deleted $count stale files (recent/index-referenced kept)"
else
  echo "DRY-RUN only — re-run with --apply to delete (owner confirmation advised)"
fi
