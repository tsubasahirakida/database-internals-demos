#!/bin/sh
# 使い方: sh 02-lock-queue.sh
# A が読んだだけで開いたままのところへ、B の ALTER TABLE、C の SELECT が来る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

open_session A
open_session B
open_session C
send C '\timing on'
run A 'BEGIN;'
run A 'SELECT count(*) FROM orders WHERE user_id = 42;'
run_blocked B 'ALTER TABLE orders ADD COLUMN note text;'
run_blocked C 'SELECT status FROM orders WHERE id = 1;'

printf '\n--- 4つ目の接続から locks.sql\n'
docker compose exec -T db psql -U postgres -d app -f - <locks.sql

sleep 5
run A 'COMMIT;'
resume B
resume C
close_sessions
docker compose exec -T db psql -U postgres -d app -q -c 'ALTER TABLE orders DROP COLUMN note'
