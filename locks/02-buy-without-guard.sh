#!/bin/sh
# 使い方: sh 02-buy-without-guard.sh
# 在庫1の商品を、守りなしで2人が買う
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

reset() {
  docker compose exec -T db psql -U postgres -d app -q \
    -c 'TRUNCATE purchases RESTART IDENTITY' -c 'UPDATE products SET stock = 1, version = 1'
}
RESULT='SELECT stock, (SELECT count(*) FROM purchases) AS sold FROM products WHERE id = 1;'

reset
open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A 'SELECT stock FROM products WHERE id = 1;'
run B 'SELECT stock FROM products WHERE id = 1;'
# アプリは在庫が1以上だと判断し、計算した値を書く
run A "UPDATE products SET stock = 0 WHERE id = 1;"
run A "INSERT INTO purchases (product_id, buyer) VALUES (1, 'A');"
run_blocked B "UPDATE products SET stock = 0 WHERE id = 1;"
run A 'COMMIT;'
resume B
run B "INSERT INTO purchases (product_id, buyer) VALUES (1, 'B');"
run B 'COMMIT;'
run A "$RESULT"
close_sessions
