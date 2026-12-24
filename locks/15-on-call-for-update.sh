#!/bin/sh
# 使い方: sh 15-on-call-for-update.sh
# 第13章の当直の例を、数える行をロックする形にして Read Committed で実行する
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q \
  -c 'SET client_min_messages = warning' \
  -c 'DROP TABLE IF EXISTS doctors' \
  -c 'CREATE TABLE doctors (id integer PRIMARY KEY, name text NOT NULL, on_call boolean NOT NULL)' \
  -c "INSERT INTO doctors VALUES (1, '佐藤', true), (2, '鈴木', true)"
LOCK='SELECT id, name FROM doctors WHERE on_call ORDER BY id FOR UPDATE;'

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$LOCK"
run_blocked B "$LOCK"
run A 'UPDATE doctors SET on_call = false WHERE id = 1;'
run A 'COMMIT;'
resume B
run B 'COMMIT;'
close_sessions
