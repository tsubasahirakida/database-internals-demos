#!/bin/sh
# 使い方: sh 09-skip-locked.sh
# 2つのワーカーが、ロックされた仕事を飛ばして、別々の仕事を取る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

docker compose exec -T db psql -U postgres -d app -q -c "UPDATE jobs SET status = 'ready'"
TAKE="SELECT id, payload FROM jobs WHERE status = 'ready' ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED;"

open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$TAKE"
run B "$TAKE"
run A "UPDATE jobs SET status = 'done' WHERE id = 1;"
run B "UPDATE jobs SET status = 'done' WHERE id = 2;"
run A 'COMMIT;'
run B 'COMMIT;'
run A 'SELECT id, payload, status FROM jobs ORDER BY id;'
close_sessions
