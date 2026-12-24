SET timezone = 'Asia/Tokyo';

-- 1) user_id が先
CREATE INDEX orders_user_created_idx ON orders (user_id, created_at);
ANALYZE orders;

SELECT * FROM orders
WHERE user_id = 42 AND created_at >= '2025-10-01' \g /dev/null

\echo '--- (user_id, created_at)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders
WHERE user_id = 42 AND created_at >= '2025-10-01';

-- 先頭の列だけの条件にも使える
SELECT * FROM orders WHERE user_id = 42 \g /dev/null

\echo '--- (user_id, created_at) に user_id だけ'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

\echo '--- 大きさ'
SELECT pg_relation_size('orders_user_created_idx') / 8192 AS pages;

DROP INDEX orders_user_created_idx;

-- 2) created_at が先
CREATE INDEX orders_created_user_idx ON orders (created_at, user_id);
ANALYZE orders;

SELECT * FROM orders
WHERE user_id = 42 AND created_at >= '2025-10-01' \g /dev/null

\echo '--- (created_at, user_id)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders
WHERE user_id = 42 AND created_at >= '2025-10-01';

\echo '--- 大きさ'
SELECT pg_relation_size('orders_created_user_idx') / 8192 AS pages;

DROP INDEX orders_created_user_idx;
