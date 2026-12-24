#!/bin/sh
# 使い方: sh run-db.sh 04-read-then-write-rr.ts
# カウンタを 0 に戻し、同じスクリプトを2つのプロセスで同時に動かす
cd "$(dirname "$0")" || exit 1
psql() {
  docker compose exec -T db psql -U postgres -d app "$@"
}
psql -q -c 'UPDATE counters SET n = 0 WHERE id = 1'
node "$1" &
node "$1" &
wait
psql -c 'SELECT n FROM counters WHERE id = 1'
