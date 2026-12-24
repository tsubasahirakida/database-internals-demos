#!/bin/sh
# 使い方: sh 06-check.sh
# 復旧先の中身を確かめる。読み取りだけできる状態で止まっている
cd "$(dirname "$0")" || exit 1

docker compose --profile restore logs restore |
  grep -E 'point-in-time|redo|recovery|ready to accept' | sed 's/^[^|]*| //'

docker compose --profile restore exec -T restore psql -U postgres -d app <<'SQL'
SELECT pg_is_in_recovery(), pg_get_wal_replay_pause_state();
SELECT count(*), max(status) FILTER (WHERE id > 1000000) AS last_status FROM orders;
SQL
