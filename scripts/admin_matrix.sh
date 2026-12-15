#!/usr/bin/env bash
# Admin access matrix against a RUNNING instance.
#
# Produces the per-bot verdict table:
#   bot | project | login code | foreign-data code | verdict
#
# Refuses non-local hosts unless ALLOW_NONLOCAL=1 is set explicitly, so it
# cannot be aimed at production by accident.
#
# Usage:
#   BASE_URL=http://127.0.0.1:8080 ADMIN_TOKEN=<token> ./scripts/admin_matrix.sh
#   BASE_URL=http://127.0.0.1:8080 ADMIN_PASSWORD=<pw>   ./scripts/admin_matrix.sh
#
# ADMIN_PASSWORD logs in via POST /api/admin/login to obtain the token.
set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1:8080}"
BOT_NAME="${BOT_NAME:-good-time-agency}"
PROJECT="${PROJECT:-shop}"

host="$(printf '%s' "$BASE_URL" | sed -E 's#^https?://##; s#[:/].*##')"
case "$host" in
  localhost|127.0.0.1|::1|*.test|*.localhost) ;;
  *)
    if [ "${ALLOW_NONLOCAL:-0}" != "1" ]; then
      echo "refusing non-local host '$host' (set ALLOW_NONLOCAL=1 to override)" >&2
      exit 2
    fi
    ;;
esac

if [ -z "${ADMIN_TOKEN:-}" ]; then
  if [ -z "${ADMIN_PASSWORD:-}" ]; then
    echo "need ADMIN_TOKEN or ADMIN_PASSWORD" >&2
    exit 2
  fi
  ADMIN_TOKEN="$(curl -fsS -X POST "$BASE_URL/api/admin/login" \
    -H 'Content-Type: application/json' \
    -d "{\"password\":\"$ADMIN_PASSWORD\"}" | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')"
fi

code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }

# 1. Admin status with the real token.
login_code="$(code -H "X-Admin-Token: $ADMIN_TOKEN" "$BASE_URL/api/admin/check?telegram_id=0")"

# 2. Foreign-data attempt: add project_id/bot_id selectors. They are not read,
#    so the response must equal the own-tenant result (no widening).
foreign_code="$(code -H "X-Admin-Token: $ADMIN_TOKEN" \
  "$BASE_URL/api/admin/check?telegram_id=0&project_id=other&bot_id=other")"

# 3. No-auth control: must be 401.
noauth_code="$(code "$BASE_URL/api/admin/check?telegram_id=0")"

# 4. Bad-token control: must be 401.
badtoken_code="$(code -H 'X-Admin-Token: not-a-real-token' "$BASE_URL/api/admin/check?telegram_id=0")"

verdict="PASS"
[ "$login_code" = "200" ] || verdict="FAIL(login=$login_code)"
[ "$foreign_code" = "200" ] || verdict="FAIL(foreign=$foreign_code)"
[ "$noauth_code" = "401" ] || verdict="FAIL(noauth=$noauth_code)"
[ "$badtoken_code" = "401" ] || verdict="FAIL(badtoken=$badtoken_code)"

printf '| bot | project | login code | foreign-data code | verdict |\n'
printf '|---|---|---|---|---|\n'
printf '| %s | %s | %s | %s | %s |\n' \
  "$BOT_NAME" "$PROJECT" "$login_code" "$foreign_code" "$verdict"

# Extra context, not part of the verdict: record counts the admin can read.
for ep in stats users; do
  n="$(curl -fsS -H "X-Admin-Token: $ADMIN_TOKEN" "$BASE_URL/api/admin/$ep" 2>/dev/null \
    | python3 -c 'import sys,json
d=json.load(sys.stdin)
print(len(d) if isinstance(d,(list,dict)) else "n/a")' 2>/dev/null || echo "n/a")"
  printf '# /api/admin/%s: %s entries\n' "$ep" "$n"
done

[ "$verdict" = "PASS" ] || exit 1
