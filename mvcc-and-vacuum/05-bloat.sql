DROP TABLE IF EXISTS orders;

SELECT setseed(0.42);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
)
-- デモ専用。大きさの変化を自分の VACUUM だけで見るため、自動の VACUUM を止める
WITH (autovacuum_enabled = off);

INSERT INTO orders (user_id, status, created_at)
SELECT
  1 + (random() * 9999)::integer,
  CASE
    WHEN r < 0.6 THEN 'paid'
    WHEN r < 0.9 THEN 'shipped'
    WHEN r < 0.97 THEN 'pending'
    ELSE 'cancelled'
  END,
  timestamptz '2025-01-01 00:00+09' + n * interval '30 seconds'
FROM (SELECT n, random() AS r FROM generate_series(1, 1000000) AS n) AS s;

VACUUM ANALYZE orders;

\echo '--- 作った直後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;

-- 全部の行を更新する（値は同じでも、新しいバージョンが作られる）
UPDATE orders SET status = status;
\echo '--- 1回目の全行 UPDATE の後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;

VACUUM orders;
\echo '--- VACUUM の後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;

UPDATE orders SET status = status;
\echo '--- 2回目の全行 UPDATE の後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;

VACUUM orders;
\echo '--- 2回目の VACUUM の後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;

-- 縮まない理由を見る。行がどのページにあるか
\echo '--- 後半（7,404 ページ目以降）に残っている行'
SELECT count(*) AS rows, max((ctid::text::point)[0]::integer) AS last_page
FROM orders
WHERE (ctid::text::point)[0]::integer >= 7404;

-- 本当に縮めたいときは、テーブルを作り直す（19 以降）。実行中は読み書きできない
REPACK orders;
\echo '--- REPACK の後'
SELECT pg_relation_size('orders') / 8192 AS pages,
       pg_size_pretty(pg_relation_size('orders')) AS table_size,
       pg_size_pretty(pg_indexes_size('orders')) AS index_size;
