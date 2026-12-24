#!/bin/sh
# 使い方: sh 03-read-then-write.sh
# 2つのセッションが、同じ値を読んでから1足して書き戻す
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

for level in 'READ COMMITTED' 'REPEATABLE READ'; do
  printf '\n========== %s ==========\n' "$level"
  docker compose exec -T db psql -U postgres -d app -q -c 'UPDATE counters SET n = 10'
  open_session A
  open_session B
  run A "BEGIN ISOLATION LEVEL $level;"
  run B "BEGIN ISOLATION LEVEL $level;"
  run A 'SELECT n FROM counters WHERE id = 1;'
  run B 'SELECT n FROM counters WHERE id = 1;'
  run A 'UPDATE counters SET n = 11 WHERE id = 1;'
  run_blocked B 'UPDATE counters SET n = 11 WHERE id = 1;'
  run A 'COMMIT;'
  resume B
  run B 'COMMIT;'
  run A 'SELECT n FROM counters WHERE id = 1;'
  close_sessions
  WORK="$(mktemp -d)"
done
