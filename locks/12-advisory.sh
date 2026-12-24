#!/bin/sh
# 使い方: sh 12-advisory.sh
# 行ではないものに、番号を名前にしてロックをかける
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

# 1 は「利用者ごとの集計」という用途の番号、42 は利用者の番号（アプリで決める）
TRY='SELECT pg_try_advisory_xact_lock(1, 42);'

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$TRY"
run B "$TRY"
run A 'COMMIT;'
run B "$TRY"
run B 'COMMIT;'
close_sessions
