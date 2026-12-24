#!/bin/sh
# 使い方: sh 08-promote.sh
# 復旧先をここで確定し、書き込めるようにする
cd "$(dirname "$0")" || exit 1

docker compose --profile restore exec -T restore psql -U postgres -d app <<'SQL'
SELECT pg_wal_replay_resume();
SELECT pg_sleep(2);
SELECT pg_is_in_recovery();
SELECT timeline_id FROM pg_control_checkpoint();
INSERT INTO orders (user_id, status) VALUES (1, 'after-restore') RETURNING id;
SQL
