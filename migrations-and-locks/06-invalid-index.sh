#!/bin/sh
# 使い方: sh 06-invalid-index.sh
# CONCURRENTLY が途中で失敗すると、INVALID なインデックスが残る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

open_session A
open_session B
run A 'BEGIN;'
run A "INSERT INTO orders (user_id, status) VALUES (1, 'pending');"
run B "SET lock_timeout = '2s';"
run_blocked B 'CREATE INDEX CONCURRENTLY orders_created_at_idx ON orders (created_at);'
resume B
run B '\d orders'
run A 'ROLLBACK;'
run B 'DROP INDEX CONCURRENTLY orders_created_at_idx;'

# 重複のある列に、一意インデックスを作る
run B 'CREATE UNIQUE INDEX CONCURRENTLY orders_user_id_key ON orders (user_id);'
run B "SELECT indexrelid::regclass AS index, indisvalid FROM pg_index WHERE indrelid = 'orders'::regclass;"
run B 'DROP INDEX CONCURRENTLY orders_user_id_key;'
close_sessions
