DROP STATISTICS IF EXISTS orders_month_stats;
ANALYZE orders;

SELECT count(*) FROM orders
WHERE date_trunc('month', created_at AT TIME ZONE 'Asia/Tokyo') = '2025-03-01' \g /dev/null

\echo '--- 式の統計なし'
EXPLAIN (ANALYZE, TIMING OFF, BUFFERS OFF)
SELECT * FROM orders
WHERE date_trunc('month', created_at AT TIME ZONE 'Asia/Tokyo') = '2025-03-01';

CREATE STATISTICS orders_month_stats
  ON (date_trunc('month', created_at AT TIME ZONE 'Asia/Tokyo')) FROM orders;
ANALYZE orders;

\echo '--- 式の統計あり'
EXPLAIN (ANALYZE, TIMING OFF, BUFFERS OFF)
SELECT * FROM orders
WHERE date_trunc('month', created_at AT TIME ZONE 'Asia/Tokyo') = '2025-03-01';

DROP STATISTICS orders_month_stats;
ANALYZE orders;
