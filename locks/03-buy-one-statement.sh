#!/bin/sh
# 使い方: sh 03-buy-one-statement.sh
# 確認と減算を1文にまとめる
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q \
  -c 'TRUNCATE purchases RESTART IDENTITY' -c 'UPDATE products SET stock = 1, version = 1'
BUY='UPDATE products SET stock = stock - 1 WHERE id = 1 AND stock > 0;'

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$BUY"
run_blocked B "$BUY"
run A 'COMMIT;'
resume B
run B 'COMMIT;'
run A 'SELECT stock FROM products WHERE id = 1;'
close_sessions
