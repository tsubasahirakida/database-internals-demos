#!/bin/sh
# 使い方: sh 05-buy-version.sh
# 版の列（楽観ロック）。更新の条件に、読んだ時点の version を入れる
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q \
  -c 'TRUNCATE purchases RESTART IDENTITY' -c 'UPDATE products SET stock = 1, version = 1'
READ='SELECT stock, version FROM products WHERE id = 1;'
WRITE='UPDATE products SET stock = 0, version = version + 1 WHERE id = 1 AND version = 1;'

open_session A
open_session B
run A "$READ"
run B "$READ"
run A "$WRITE"
run B "$WRITE"
run A "$READ"
close_sessions
