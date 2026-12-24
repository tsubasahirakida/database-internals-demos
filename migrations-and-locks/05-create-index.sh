#!/bin/sh
# 使い方: sh 05-create-index.sh
# 書き込み中のトランザクションがある所で、インデックスを2通りで作る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

INSERT='INSERT INTO orders (user_id, status) VALUES'

for option in '' 'CONCURRENTLY '; do
  printf '\n========== CREATE INDEX %s==========\n' "$option"
  open_session A
  open_session B
  open_session C
  run A 'BEGIN;'
  run A "$INSERT (1, 'pending');"
  run_blocked B "CREATE INDEX ${option}orders_created_at_idx ON orders (created_at);"
  run_blocked C "$INSERT (2, 'pending');"
  run A 'COMMIT;'
  resume B
  resume C
  run B 'DROP INDEX orders_created_at_idx;'
  close_sessions
  WORK="$(mktemp -d)"
done
