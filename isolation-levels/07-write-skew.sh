#!/bin/sh
# 使い方: sh 07-write-skew.sh
# 2人の当直医が、同時に「自分のほかに当直がいる」ことを確かめて、自分を外す
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

COUNT='SELECT count(*) FROM doctors WHERE on_call;'

# A と B の分離レベル。3通り目は、片方だけ Serializable
for pair in 'REPEATABLE READ:REPEATABLE READ' 'SERIALIZABLE:SERIALIZABLE' 'SERIALIZABLE:READ COMMITTED'; do
  level_a="${pair%:*}"
  level_b="${pair#*:}"
  printf '\n========== A: %s / B: %s ==========\n' "$level_a" "$level_b"
  docker compose exec -T db psql -U postgres -d app -q -c 'UPDATE doctors SET on_call = true'
  open_session A
  open_session B
  run A "BEGIN ISOLATION LEVEL $level_a;"
  run B "BEGIN ISOLATION LEVEL $level_b;"
  run A "$COUNT"
  run B "$COUNT"
  run A 'UPDATE doctors SET on_call = false WHERE id = 1;'
  run B 'UPDATE doctors SET on_call = false WHERE id = 2;'
  run A 'COMMIT;'
  run B 'COMMIT;'
  run A "$COUNT"
  close_sessions
  WORK="$(mktemp -d)"
done
