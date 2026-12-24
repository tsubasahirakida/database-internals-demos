#!/bin/sh
# 使い方: sh 03-lock-timeout.sh
# 02 と同じ状況で、B に lock_timeout を付ける
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

open_session A
open_session B
open_session C
send C '\timing on'
run A 'BEGIN;'
run A 'SELECT count(*) FROM orders WHERE user_id = 42;'
run B "SET lock_timeout = '2s';"
run_blocked B 'ALTER TABLE orders ADD COLUMN note text;'
run_blocked C 'SELECT status FROM orders WHERE id = 1;'
resume B
resume C
run A 'COMMIT;'
close_sessions
