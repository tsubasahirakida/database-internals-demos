#!/bin/sh
# 使い方: sh 02-read-twice.sh
# 同じトランザクションの中で2回読む間に、別のセッションが更新してコミットする
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

for level in 'READ COMMITTED' 'REPEATABLE READ'; do
  printf '\n========== %s ==========\n' "$level"
  docker compose exec -T db psql -U postgres -d app -q -c 'UPDATE counters SET n = 10'
  open_session A
  open_session B
  run A "BEGIN ISOLATION LEVEL $level;"
  run A 'SELECT n FROM counters WHERE id = 1;'
  run B 'UPDATE counters SET n = 20 WHERE id = 1;'
  run A 'SELECT n FROM counters WHERE id = 1;'
  run A 'COMMIT;'
  close_sessions
  WORK="$(mktemp -d)"
done
