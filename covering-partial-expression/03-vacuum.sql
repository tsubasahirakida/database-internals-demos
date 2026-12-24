SET timezone = 'Asia/Tokyo';

\echo '--- ふつうの VACUUM'
VACUUM (VERBOSE) orders;
SELECT all_visible FROM pg_visibility_map_summary('orders');
SELECT created_at FROM orders WHERE user_id = 42 \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at FROM orders WHERE user_id = 42;

\echo '--- インデックスの掃除も必ず行う VACUUM'
VACUUM (INDEX_CLEANUP ON) orders;
SELECT all_visible FROM pg_visibility_map_summary('orders');
SELECT created_at FROM orders WHERE user_id = 42 \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at FROM orders WHERE user_id = 42;
