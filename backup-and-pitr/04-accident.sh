#!/bin/sh
# 使い方: sh 04-accident.sh
# 注文が入り、時刻を控え、WHERE のない DELETE が流れ、その後も注文が入る
cd "$(dirname "$0")" || exit 1

psql() {
  docker compose exec -T db psql -U postgres -d app -At -c "$1"
}
add_order() {
  psql "INSERT INTO orders (user_id, status) VALUES (1, '$1')"
}

add_order before-accident
sleep 1
psql 'SELECT now()' >target-time.txt
echo "戻したい時刻: $(cat target-time.txt)"
sleep 1

echo '--- 事故'
psql 'DELETE FROM orders'
add_order after-accident
psql 'SELECT count(*) FROM orders'

# 書き込み中の WAL ファイルを区切り、アーカイブされるまで待つ
segment="$(psql 'SELECT pg_walfile_name(pg_switch_wal())')"
until [ "$(psql "SELECT last_archived_wal >= '$segment' FROM pg_stat_archiver")" = t ]; do
  sleep 1
done
echo "アーカイブ済み: $segment"
