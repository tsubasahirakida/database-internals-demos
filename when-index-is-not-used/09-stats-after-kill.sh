#!/bin/sh
# 強制終了の後、idx_scan と stats_reset がどうなるかを見る
set -eu
Q="SELECT indexrelname, idx_scan, stats_reset FROM pg_stat_user_indexes ORDER BY 1"
docker compose exec -T db psql -U postgres -d app -c "SELECT count(*) FROM orders WHERE id = 1" -c "SELECT pg_stat_force_next_flush()" -c "$Q"
docker compose kill -s KILL db
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -c "$Q"
