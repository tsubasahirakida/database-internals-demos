#!/bin/sh
# 自分の書き込みが再生されるまで待ってから、待機系を読む（PostgreSQL 19 以降）
set -e
cd "$(dirname "$0")"

primary() { docker compose exec -T primary psql -U postgres -d app "$@"; }
standby() { docker compose exec -T standby psql -U postgres -d app "$@"; }

standby -c "ALTER SYSTEM SET recovery_min_apply_delay = '5s'" -c 'SELECT pg_reload_conf()' >/dev/null
sleep 1

# 書いた後で、WAL の今の位置を控える
primary -c "UPDATE orders SET status = 'shipped' WHERE id = 2"
lsn="$(primary -Atc 'SELECT pg_current_wal_insert_lsn()')"
echo "控えた LSN: $lsn"

echo '--- 1 秒だけ待つ（standby）'
standby -c "WAIT FOR LSN '$lsn' WITH (TIMEOUT '1s')" 2>&1 || true

echo '--- 再生されるまで待ってから読む（standby）'
standby -c "WAIT FOR LSN '$lsn' WITH (TIMEOUT '30s')" \
        -c 'SELECT id, status FROM orders WHERE id = 2'

standby -c 'ALTER SYSTEM RESET recovery_min_apply_delay' -c 'SELECT pg_reload_conf()' >/dev/null
