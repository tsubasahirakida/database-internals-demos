#!/bin/sh
# 使い方: sh 04-read-while-writing.sh
# セッション A が更新して COMMIT しないあいだに、セッション B が同じ行を読む
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q -c 'TRUNCATE products RESTART IDENTITY' \
  -c "INSERT INTO products (name, stock) VALUES ('マグカップ', 30)"

open_session A
open_session B

run A 'BEGIN;'
run A "UPDATE products SET stock = 29 WHERE id = 1;"
run A 'SELECT ctid, xmin, xmax, stock FROM products WHERE id = 1;'
run B 'SELECT ctid, xmin, xmax, stock FROM products WHERE id = 1;'
run A 'COMMIT;'
run B 'SELECT ctid, xmin, xmax, stock FROM products WHERE id = 1;'

close_sessions
