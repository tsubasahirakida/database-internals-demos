SET timezone = 'Asia/Tokyo';

-- 1列ずつのインデックスを3つ
CREATE INDEX orders_user_id_idx ON orders (user_id);
CREATE INDEX orders_status_idx ON orders (status);
CREATE INDEX orders_created_at_idx ON orders (created_at);
ANALYZE orders;

SELECT * FROM orders WHERE user_id = 42 AND status = 'cancelled' \g /dev/null
\echo '--- 1列ずつ2つ：user_id と status'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 AND status = 'cancelled';

SELECT * FROM orders WHERE user_id = 42 AND created_at >= '2025-10-01' \g /dev/null
\echo '--- 1列ずつ2つ：user_id と created_at'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 AND created_at >= '2025-10-01';

\echo '--- 大きさ（ページ数）'
CREATE INDEX orders_user_created_idx ON orders (user_id, created_at);
SELECT relname, relpages
FROM pg_class
WHERE relname IN ('orders_user_id_idx', 'orders_status_idx',
                  'orders_created_at_idx', 'orders_user_created_idx')
ORDER BY relname;

DROP INDEX orders_user_id_idx, orders_status_idx,
           orders_created_at_idx, orders_user_created_idx;
