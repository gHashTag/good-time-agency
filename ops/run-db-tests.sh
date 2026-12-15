#!/bin/sh
# ui-loop: one-command DB integration gate (local-only convenience).
# Spins a throwaway Postgres on TCP 127.0.0.1 (embedded pgserver binaries
# via python3, no brew/docker needed), then runs the full ignored suite
# one test binary at a time (--test-threads=1: fresh-DB migration race,
# see issue #45 comment). Prints a PASS/FAIL matrix.
#
# Requirements: python3 with the `pgserver` package
#   python3 -m pip install --user pgserver
# Nothing else is needed; the DB is throwaway, lives in /tmp and is
# wiped on start.
#
# Usage: ops/run-db-tests.sh          # full sweep
set -eu

BIN=$(python3 - <<'EOF'
import pgserver, os
print(os.path.join(os.path.dirname(pgserver.__file__), 'pginstall', 'bin'))
EOF
)
PGDATA=/tmp/phi-pg-tcp
PORT=${DBTEST_PORT:-15432}

rm -rf "$PGDATA"
"$BIN/initdb" -D "$PGDATA" -U postgres --no-locale -E UTF8 > /dev/null
"$BIN/pg_ctl" -D "$PGDATA" -o "-p $PORT -c listen_addresses=127.0.0.1" -l /tmp/phi-pg-tcp.log start > /dev/null
trap '"$BIN/pg_ctl" -D "$PGDATA" stop -m fast > /dev/null 2>&1' EXIT
sleep 2
"$BIN/psql" -h 127.0.0.1 -p "$PORT" -U postgres -c "CREATE DATABASE woody_bot_test;" > /dev/null

export DATABASE_URL="postgresql://postgres@127.0.0.1:$PORT/woody_bot_test"
fail=0
for t in $(ls tests/*.rs | sed 's|tests/||;s|\.rs||'); do
  if cargo test --features backend --test "$t" -- --ignored --test-threads=1 2>&1 \
       | grep '^test result' | grep -q '^test result: ok'; then
    echo "PASS $t"
  else
    echo "FAIL $t"
    fail=1
  fi
done
exit $fail
