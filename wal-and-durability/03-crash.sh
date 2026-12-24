#!/bin/sh
# COMMIT 済みの行と、COMMIT していない行を作ってから、DB を強制終了して起動し直す
cd "$(dirname "$0")" || exit 1
psql() { docker compose exec -T db psql -U postgres -d app -At "$@"; }

psql -c 'CHECKPOINT' >/dev/null
start="$(psql -c 'SELECT pg_current_wal_insert_lsn()')"

# 1. COMMIT しないトランザクションを裏で開いたままにする
psql <<'SQL' >/dev/null 2>&1 &
BEGIN;
INSERT INTO products (name, category, price, stock) VALUES ('uncommitted-row', 'kitchen', 1, 1);
SELECT pg_sleep(60);
SQL

until [ "$(psql -c "SELECT count(*) FROM pg_stat_activity WHERE wait_event = 'PgSleep'")" = 1 ]; do
  sleep 0.2
done

# 2. こちらは COMMIT する（psql は1文ごとに自動で COMMIT する）
psql -c "INSERT INTO products (name, category, price, stock) VALUES ('committed-row', 'kitchen', 1, 1)"

file="$(psql -c "SELECT current_setting('data_directory') || '/' || pg_relation_filepath('products')")"
echo "--- データファイル内の committed-row の行数"
docker compose exec -T db grep -c 'committed-row' "$file"

end="$(psql -c 'SELECT pg_current_wal_insert_lsn()')"

# 3. 後片付けをさせずに強制終了する
docker compose kill -s KILL db
wait

since="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
docker compose up -d --wait

echo "--- 起動時のログ"
docker compose logs --since "$since" db | grep -E 'interrupted|not properly shut down|redo starts|redo done|ready to accept'

echo "--- 残った行"
psql -c "SELECT name FROM products WHERE name LIKE '%committed-row' ORDER BY name"

echo "--- 落ちる前に書かれていた WAL（products への INSERT と COMMIT）"
docker compose exec -T -u postgres db pg_waldump \
  -p /var/lib/postgresql/19/docker/pg_wal -s "$start" -e "$end" \
  -r Heap -r Transaction
