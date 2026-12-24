#!/bin/sh
# 使い方: sh 08-timeout-nowait.sh
# 待ち続けないための NOWAIT と lock_timeout
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

open_session A
open_session B
run A 'BEGIN;'
run A 'SELECT * FROM accounts WHERE id = 1 FOR UPDATE;'
run B 'SELECT * FROM accounts WHERE id = 1 FOR UPDATE NOWAIT;'
run B 'BEGIN;'
run B "SET LOCAL lock_timeout = '2s';"
run B 'UPDATE accounts SET balance = balance - 1 WHERE id = 1;'
run B 'ROLLBACK;'
run A 'ROLLBACK;'
close_sessions
