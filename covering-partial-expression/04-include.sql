SET timezone = 'Asia/Tokyo';

SELECT created_at, status FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- (user_id, created_at)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at, status FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

CREATE INDEX orders_user_created_status_idx
  ON orders (user_id, created_at) INCLUDE (status);

\echo '--- 大きさ（ページ数）'
SELECT relname, relpages FROM pg_class
WHERE relname IN ('orders_user_created_idx', 'orders_user_created_status_idx')
ORDER BY relname;

DROP INDEX orders_user_created_idx;
ANALYZE orders;

SELECT created_at, status FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- INCLUDE (status) あり'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at, status FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

DROP INDEX orders_user_created_status_idx;
