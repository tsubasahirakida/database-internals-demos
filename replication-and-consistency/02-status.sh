#!/bin/sh
# 待機系がどこまで受け取り、再生したかをプライマリで見る
set -e
cd "$(dirname "$0")"

primary() { docker compose exec -T primary psql -U postgres -d app "$@"; }
standby() { docker compose exec -T standby psql -U postgres -d app "$@"; }

status() {
  primary -c "SELECT application_name, state, sync_state,
                     pg_current_wal_lsn() AS current_lsn, sent_lsn, replay_lsn
              FROM pg_stat_replication"
}

echo '--- pg_is_in_recovery()（primary / standby）'
primary -Atc 'SELECT pg_is_in_recovery()'
standby -Atc 'SELECT pg_is_in_recovery()'

echo '--- INSERT の前'
status

primary -c "INSERT INTO orders (status) SELECT 'paid' FROM generate_series(1, 10000)"
sleep 1

echo '--- INSERT の後'
status

echo '--- 件数（primary / standby）'
primary -Atc 'SELECT count(*) FROM orders'
standby -Atc 'SELECT count(*) FROM orders'
