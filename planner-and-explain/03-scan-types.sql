-- 空読み
SELECT * FROM orders WHERE user_id = 42 \g /dev/null
SELECT * FROM orders WHERE user_id <= 100 \g /dev/null
SELECT * FROM orders WHERE user_id <= 5000 \g /dev/null

\echo '--- user_id = 42（約0.01%）'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

\echo '--- user_id <= 100（約1%）'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT * FROM orders WHERE user_id <= 100;

\echo '--- user_id <= 5000（約50%）'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT * FROM orders WHERE user_id <= 5000;

SELECT * FROM orders WHERE user_id <= 6000 \g /dev/null
\echo '--- user_id <= 6000（約60%）'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT * FROM orders WHERE user_id <= 6000;

-- id と created_at は、テーブルの中の並びと同じ順に入れた
SELECT * FROM orders WHERE id <= 10000 \g /dev/null
\echo '--- id <= 10000（約1%。行が固まっている）'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT * FROM orders WHERE id <= 10000;

\echo '--- 列の値の並びと、テーブルの中の並びの相関'
SELECT attname, correlation FROM pg_stats
WHERE tablename = 'orders' AND attname IN ('id', 'user_id', 'created_at')
ORDER BY attname;

\echo '--- pg_stats（status と user_id）'
SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats
WHERE tablename = 'orders' AND attname = 'status';

SELECT attname, n_distinct, most_common_vals IS NULL AS no_mcv,
       array_length(histogram_bounds::text::text[], 1) AS histogram_bounds
FROM pg_stats
WHERE tablename = 'orders' AND attname = 'user_id';

SELECT reltuples, relpages FROM pg_class WHERE relname = 'orders';
