#!/bin/sh
# 使い方: sh 10-missing-row.sh
# まだない行は FOR UPDATE でロックできない。UNIQUE 制約で守る
cd "$(dirname "$0")" || exit 1
. ./sessions.sh

CHECK="SELECT * FROM user_coupons WHERE user_id = 7 AND code = 'WELCOME' FOR UPDATE;"
ADD="INSERT INTO user_coupons (user_id, code) VALUES (7, 'WELCOME');"

for unique in no yes; do
  printf '\n========== UNIQUE 制約: %s ==========\n' "$unique"
  docker compose exec -T db psql -U postgres -d app -q \
    -c 'SET client_min_messages = warning' \
    -c 'TRUNCATE user_coupons' \
    -c 'ALTER TABLE user_coupons DROP CONSTRAINT IF EXISTS user_coupons_once'
  if [ "$unique" = yes ]; then
    docker compose exec -T db psql -U postgres -d app -q \
      -c 'ALTER TABLE user_coupons ADD CONSTRAINT user_coupons_once UNIQUE (user_id, code)'
  fi
  open_session A
  open_session B
  run A 'BEGIN;'
  run B 'BEGIN;'
  run A "$CHECK"
  run B "$CHECK"
  run A "$ADD"
  run_blocked B "$ADD"
  run A 'COMMIT;'
  resume B
  run B 'COMMIT;'
  run A 'SELECT count(*) FROM user_coupons;'
  close_sessions
  WORK="$(mktemp -d)"
done
