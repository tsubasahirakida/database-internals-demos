#!/bin/sh
# 同期レプリケーションにして、待機系を止めると COMMIT がどうなるかを見る
set -e
cd "$(dirname "$0")"

primary() { docker compose exec -T primary psql -U postgres -d app "$@"; }

primary -c "ALTER SYSTEM SET synchronous_standby_names = '*'" -c 'SELECT pg_reload_conf()' >/dev/null
sleep 1
echo '--- sync_state'
primary -Atc 'SELECT sync_state FROM pg_stat_replication'

docker compose stop standby

echo '--- 待機系を止めてから INSERT する（バックグラウンドで実行）'
primary -c "INSERT INTO orders (status) VALUES ('sync-test')" > 06-insert.log 2>&1 &
sleep 3

echo '--- 3 秒後：INSERT のセッションは何を待っているか'
primary -c "SELECT state, wait_event_type, wait_event, query
            FROM pg_stat_activity WHERE query LIKE 'INSERT%'"

echo '--- 別のセッションから見た行数'
primary -c "SELECT count(*) FROM orders WHERE status = 'sync-test'"

echo '--- 待つのをやめさせる'
primary -c "SELECT pg_cancel_backend(pid) FROM pg_stat_activity WHERE query LIKE 'INSERT%'"
wait

echo '--- INSERT を流したセッションの出力'
cat 06-insert.log
rm 06-insert.log

echo '--- 別のセッションから見た行数'
primary -c "SELECT count(*) FROM orders WHERE status = 'sync-test'"

primary -c 'ALTER SYSTEM RESET synchronous_standby_names' -c 'SELECT pg_reload_conf()' >/dev/null
docker compose start standby
