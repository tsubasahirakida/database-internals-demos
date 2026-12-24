CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX items_name_trgm_idx ON items USING gin (name gin_trgm_ops);
ANALYZE items;

SELECT count(*) FROM items WHERE name LIKE '%c4ca4%' \g /dev/null
\echo '--- 中間一致：英数字'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE name LIKE '%c4ca4%';

SELECT count(*) FROM items WHERE name LIKE '%抹茶碗%' \g /dev/null
\echo '--- 中間一致：日本語3文字'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE name LIKE '%抹茶碗%';

SELECT count(*) FROM items WHERE name LIKE '%抹茶%' \g /dev/null
\echo '--- 中間一致：日本語2文字'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE name LIKE '%抹茶%';

\echo '--- 2文字で、インデックスを使わせる（確認用）'
SET enable_seqscan = off;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE name LIKE '%抹茶%';
RESET enable_seqscan;

DROP INDEX items_name_trgm_idx;

\echo '--- ロケールによる違い（このデータベースは en_US.utf8）'
SELECT show_trgm('cat') AS cat, show_trgm('抹茶碗') AS matcha;

DROP DATABASE IF EXISTS c_locale;
CREATE DATABASE c_locale TEMPLATE template0 LOCALE 'C' ENCODING 'UTF8';
\c c_locale
CREATE EXTENSION pg_trgm;
\echo '--- C ロケールのデータベース'
SELECT show_trgm('cat') AS cat, show_trgm('抹茶碗') AS matcha;
