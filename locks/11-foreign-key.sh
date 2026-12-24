#!/bin/sh
# 使い方: sh 11-foreign-key.sh
# FOR UPDATE は、その行を外部キーで参照する INSERT も待たせる。FOR NO KEY UPDATE は待たせない
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

for mode in 'FOR UPDATE' 'FOR NO KEY UPDATE'; do
  printf '\n========== %s ==========\n' "$mode"
  open_session A
  open_session B
  run A 'BEGIN;'
  run A "SELECT stock FROM products WHERE id = 1 $mode;"
  run B 'BEGIN;'
  run_blocked B "INSERT INTO purchases (product_id, buyer) VALUES (1, 'B');"
  run A 'ROLLBACK;'
  resume B
  run B 'ROLLBACK;'
  close_sessions
  WORK="$(mktemp -d)"
done
