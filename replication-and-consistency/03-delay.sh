#!/bin/sh
# 待機系の再生を 10 秒遅らせて、古い値を読む
set -e
cd "$(dirname "$0")"

primary() { docker compose exec -T primary psql -U postgres -d app "$@"; }
standby() { docker compose exec -T standby psql -U postgres -d app "$@"; }

standby -c "ALTER SYSTEM SET recovery_min_apply_delay = '10s'" -c 'SELECT pg_reload_conf()' >/dev/null
sleep 1

echo '--- primary: id 1 の注文をキャンセルする'
primary -c "UPDATE orders SET status = 'cancelled' WHERE id = 1"

echo '--- すぐに読む（primary）'
primary -c 'SELECT id, status FROM orders WHERE id = 1'
echo '--- すぐに読む（standby）'
standby -c 'SELECT id, status FROM orders WHERE id = 1'

echo '--- このときのプライマリから見た状態'
primary -c "SELECT sent_lsn, flush_lsn, replay_lsn,
                   pg_wal_lsn_diff(sent_lsn, replay_lsn) AS bytes_not_replayed
            FROM pg_stat_replication"

sleep 11
echo '--- 11 秒後に読む（standby）'
standby -c 'SELECT id, status FROM orders WHERE id = 1'

standby -c 'ALTER SYSTEM RESET recovery_min_apply_delay' -c 'SELECT pg_reload_conf()' >/dev/null
