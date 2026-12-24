#!/bin/sh
# 使い方: sh 06-long-transaction.sh
# セッション A がトランザクションを開いたまま何もしないあいだに、
# セッション B が全行を更新して VACUUM する。A の開き方を3通り試す
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

reset() {
  docker compose exec -T db psql -U postgres -d app -q \
    -c 'SET client_min_messages = warning' \
    -c 'DROP TABLE IF EXISTS items, access_log' \
    -c 'CREATE TABLE items (id integer PRIMARY KEY, stock integer NOT NULL) WITH (autovacuum_enabled = off)' \
    -c 'INSERT INTO items SELECT n, 100 FROM generate_series(1, 10000) AS n' \
    -c 'CREATE TABLE access_log (at timestamptz NOT NULL DEFAULT now())' \
    -c 'VACUUM ANALYZE items'
}

ACTIVITY="SELECT state, backend_xid, backend_xmin, left(query, 40) AS query FROM pg_stat_activity WHERE state = 'idle in transaction';"

# $1: 見出し、$2 以降: セッション A で打つ SQL
try_case() {
  title="$1"
  shift
  printf '\n========== %s ==========\n' "$title"
  reset
  open_session A
  open_session B
  for sql in "$@"; do
    run A "$sql"
  done
  run B 'UPDATE items SET stock = stock - 1;'
  run B 'VACUUM (VERBOSE) items;'
  run B "$ACTIVITY"
  run A 'COMMIT;'
  run B 'VACUUM (VERBOSE) items;'
  close_sessions
  WORK="$(mktemp -d)"
}

try_case '1. 既定の Read Committed で、読んだだけ' \
  'BEGIN;' \
  'SELECT count(*) FROM items;'

try_case '2. Repeatable Read で、読んだだけ' \
  'BEGIN ISOLATION LEVEL REPEATABLE READ;' \
  'SELECT count(*) FROM items;'

try_case '3. Read Committed で、別のテーブルに書いた' \
  'BEGIN;' \
  'INSERT INTO access_log DEFAULT VALUES;'
