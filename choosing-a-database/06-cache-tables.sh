#!/bin/sh
# UNLOGGED テーブルとマテリアライズドビューを「キャッシュ」として使うときの性質
set -e
cd "$(dirname "$0")"

psql() { docker compose exec -T db psql -U postgres -d app "$@"; }

psql <<'SQL'
DROP MATERIALIZED VIEW IF EXISTS item_counts;
DROP TABLE IF EXISTS page_cache;

CREATE UNLOGGED TABLE page_cache (key text PRIMARY KEY, body text NOT NULL);
INSERT INTO page_cache VALUES ('/items', '<ul>...</ul>');

CREATE MATERIALIZED VIEW item_counts AS
SELECT category, count(*) AS n FROM items GROUP BY category;

INSERT INTO items (category, embedding) SELECT category, embedding FROM items WHERE id = 7;
SQL

echo '--- マテリアライズドビュー / 元のテーブル'
psql -c 'SELECT n FROM item_counts WHERE category = 7' \
     -c 'SELECT count(*) FROM items WHERE category = 7'

echo '--- REFRESH の後'
psql -c 'REFRESH MATERIALIZED VIEW item_counts' \
     -c 'SELECT n FROM item_counts WHERE category = 7'

echo '--- 強制終了の前の page_cache'
psql -c 'SELECT count(*) FROM page_cache'

docker compose kill -s KILL db
docker compose up -d --wait

echo '--- 起動し直した後の page_cache と items'
psql -c 'SELECT count(*) FROM page_cache' -c 'SELECT count(*) FROM items'
