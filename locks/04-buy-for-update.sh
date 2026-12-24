#!/bin/sh
# 使い方: sh 04-buy-for-update.sh
# 読む時点で行ロックを取る。B が待つ間に、誰が誰を待っているかも見る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q \
  -c 'TRUNCATE purchases RESTART IDENTITY' -c 'UPDATE products SET stock = 1, version = 1'
LOCK='SELECT stock FROM products WHERE id = 1 FOR UPDATE;'

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$LOCK"
run_blocked B "$LOCK"

printf '\n[3つ目の接続] 誰が誰を待っているか\n'
docker compose exec -T db psql -U postgres -d app -c "
SELECT pid,
       pg_blocking_pids(pid) AS blocked_by,
       wait_event_type,
       wait_event,
       left(query, 45) AS query
FROM pg_stat_activity
WHERE cardinality(pg_blocking_pids(pid)) > 0"

sleep 1
printf '\n[サーバーのログ] 1秒より長いロック待ち\n'
docker compose logs db 2>/dev/null | grep -A3 'still waiting for' | tail -n 4

run A 'UPDATE products SET stock = stock - 1 WHERE id = 1;'
run A "INSERT INTO purchases (product_id, buyer) VALUES (1, 'A');"
run A 'COMMIT;'
resume B
run B 'COMMIT;'
close_sessions
