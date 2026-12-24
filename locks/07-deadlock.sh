#!/bin/sh
# 使い方: sh 07-deadlock.sh
# 2つの送金が、逆の順で口座の行をロックする。2回目は順番をそろえる
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

reset() {
  docker compose exec -T db psql -U postgres -d app -q -c 'UPDATE accounts SET balance = 1000'
}
move() {
  echo "UPDATE accounts SET balance = balance + ($2) WHERE id = $1;"
}
BALANCE='SELECT id, balance FROM accounts ORDER BY id;'

printf '\n========== 逆の順（A: 1 → 2、B: 2 → 1） ==========\n'
reset
open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$(move 1 -100)"
run B "$(move 2 -100)"
run_blocked A "$(move 2 100)"
run_blocked B "$(move 1 100)"
resume B
resume A
run A 'COMMIT;'
run B 'COMMIT;'
run A "$BALANCE"
close_sessions
WORK="$(mktemp -d)"

printf '\n========== 順番をそろえる（どちらも 1 → 2） ==========\n'
reset
open_session A
open_session B
run A 'BEGIN;'
run B 'BEGIN;'
run A "$(move 1 -100)"
# B は 2 から 1 への送金だが、ロックは id の小さい順に取る
run_blocked B "$(move 1 100)"
run A "$(move 2 100)"
run A 'COMMIT;'
resume B
run B "$(move 2 -100)"
run B 'COMMIT;'
run A "$BALANCE"
close_sessions
