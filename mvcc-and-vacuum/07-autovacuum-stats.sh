#!/bin/sh
# 使い方: sh 07-autovacuum-stats.sh
# 既定の設定（autovacuum が動く）で、更新の直後と、しばらく後の統計を見る。1〜2分かかる
cd "$(dirname "$0")" || exit 1
psql() {
  docker compose exec -T db psql -U postgres -d app "$@"
}
psql -q \
  -c 'SET client_min_messages = warning' \
  -c 'DROP TABLE IF EXISTS items' \
  -c 'CREATE TABLE items (id integer PRIMARY KEY, stock integer NOT NULL)' \
  -c 'INSERT INTO items SELECT n, 100 FROM generate_series(1, 10000) AS n'
# INSERT の件数が統計に反映されてから VACUUM する
psql -q -c 'VACUUM ANALYZE items'

STATS="SELECT relname, n_live_tup, n_dead_tup, last_autovacuum::timestamp(0) AS last_autovacuum, autovacuum_count FROM pg_stat_user_tables WHERE relname = 'items'"

psql -q -c 'UPDATE items SET stock = stock - 1'
sleep 2
echo '--- 全行 UPDATE の直後'
psql -c "$STATS"

# autovacuum が次に回ってくるまで待つ（最長3分）
i=0
while [ "$(psql -A -t -c "SELECT autovacuum_count FROM pg_stat_user_tables WHERE relname = 'items'")" = "0" ]; do
  sleep 5
  i=$((i + 1))
  [ "$i" -gt 36 ] && break
done
echo "--- 待った後（約 $((i * 5)) 秒）"
psql -c "$STATS"

echo '--- 周回までの余裕'
psql -c "SELECT datname, age(datfrozenxid) AS xid_age, current_setting('autovacuum_freeze_max_age') AS freeze_max_age FROM pg_database ORDER BY datname"
