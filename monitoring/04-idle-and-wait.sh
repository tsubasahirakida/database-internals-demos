#!/bin/sh
# 使い方: sh 04-idle-and-wait.sh
# A が更新したまま放置し、B が同じ行を更新しようとして待つ
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

open_session A
open_session B
run A 'BEGIN;'
run A "UPDATE orders SET status = 'paid' WHERE id = 1;"
run_blocked B "UPDATE orders SET status = 'shipped' WHERE id = 1;"
sleep 4
printf '\n--- 3つ目の接続から activity.sql\n'
docker compose exec -T db psql -U postgres -d app -f - <activity.sql
run A 'ROLLBACK;'
resume B
close_sessions

printf '\n--- サーバーのログ\n'
docker compose logs db | grep -E 'still waiting|Process holding|acquired|duration: .*UPDATE' |
  sed 's/^[^|]*| //' | tail -4
