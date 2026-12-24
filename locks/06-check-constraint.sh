#!/bin/sh
# 使い方: sh 06-check-constraint.sh
# 守りを忘れたときの最後の砦。CHECK 制約があると、在庫は負にならない
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q \
  -c 'UPDATE products SET stock = 1, version = 1' \
  -c 'ALTER TABLE products ADD CONSTRAINT products_stock_check CHECK (stock >= 0)'
# 在庫の確認を忘れて、減らすだけの UPDATE
SELL='UPDATE products SET stock = stock - 1 WHERE id = 1;'

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$SELL"
run_blocked B "$SELL"
run A 'COMMIT;'
resume B
run B 'COMMIT;'
close_sessions
docker compose exec -T db psql -U postgres -d app -q \
  -c 'ALTER TABLE products DROP CONSTRAINT products_stock_check'
