#!/bin/sh
# チェックポイントの直後と、2回目の UPDATE で、WAL の量と中身を比べる
cd "$(dirname "$0")" || exit 1
psql() { docker compose exec -T db psql -U postgres -d app -At "$@"; }

dump() {
  # $1 から $2 までの WAL を表示する
  docker compose exec -T -u postgres db pg_waldump \
    -p /var/lib/postgresql/19/docker/pg_wal -s "$1" -e "$2" --bkp-details
}

# 実行計画を作るときに読む統計の目印を、先に書き終えておく
psql -c 'EXPLAIN UPDATE products SET stock = stock - 1 WHERE id = 500' >/dev/null
psql -c 'CHECKPOINT' >/dev/null

for n in 1 2; do
  start="$(psql -c 'SELECT pg_current_wal_insert_lsn()')"
  psql -c 'UPDATE products SET stock = stock - 1 WHERE id = 500' >/dev/null
  end="$(psql -c 'SELECT pg_current_wal_insert_lsn()')"
  bytes="$(psql -c "SELECT pg_wal_lsn_diff('${end}', '${start}')")"
  echo "--- ${n}回目の UPDATE：WAL は ${bytes} バイト"
  dump "$start" "$end"
done
