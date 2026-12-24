SET max_parallel_workers_per_gather = 0;
-- pg_stat_io の数を 05 で見るために、ここで 0 に戻す
SELECT pg_stat_reset_shared('io');

\echo '--- products（935ページ）1回目'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM products;
\echo '--- products 2回目'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM products;

\echo '--- orders 1回目'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM orders;
\echo '--- orders 2回目'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM orders;
