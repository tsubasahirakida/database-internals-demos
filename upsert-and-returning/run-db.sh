#!/bin/sh
# 使い方: sh run-db.sh 02-check-then-insert.ts
# users を空にして、同じスクリプトを2つのプロセスで同時に動かす
cd "$(dirname "$0")" || exit 1
psql() {
  docker compose exec -T db psql -U postgres -d app "$@"
}
psql -q -c 'TRUNCATE users'
node "$1" &
node "$1" &
wait
psql -c 'SELECT count(*) AS rows, count(DISTINCT email) AS emails FROM users'
