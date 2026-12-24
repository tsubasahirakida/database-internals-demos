#!/bin/sh
# 使い方: sh 08-backfill.sh
# timestamp の列を timestamptz に移す。列を足して、1万件ずつ埋める
cd "$(dirname "$0")" || exit 1

psql() {
  docker compose exec -T db psql -U postgres -d app -At -v ON_ERROR_STOP=1 -c "$1"
}

psql "SET lock_timeout = '2s'; ALTER TABLE orders ADD COLUMN shipped_at_tz timestamptz;"

max="$(psql 'SELECT max(id) FROM orders')"
from=1
batches=0
while [ "$from" -le "$max" ]; do
  # 1回の psql が1つのトランザクション。終わるたびに行ロックが外れる
  psql "UPDATE orders
           SET shipped_at_tz = shipped_at AT TIME ZONE 'Asia/Tokyo'
         WHERE id >= $from AND id < $from + 10000
           AND shipped_at_tz IS NULL AND shipped_at IS NOT NULL" >/dev/null || exit 1
  from=$((from + 10000))
  batches=$((batches + 1))
done

echo "batches: $batches"
psql "SELECT count(*) AS remaining FROM orders WHERE shipped_at IS NOT NULL AND shipped_at_tz IS NULL"
psql "SET timezone = 'Asia/Tokyo'; SELECT id, shipped_at, shipped_at_tz FROM orders WHERE id = 1"
