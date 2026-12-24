-- 100万行の orders をハッシュ表にする結合。work_mem を変えて比べる
\echo '--- work_mem の既定値'
SHOW work_mem;
SHOW hash_mem_multiplier;

SELECT count(*) FROM orders AS o JOIN order_items AS i ON i.order_id = o.id \g /dev/null

\echo '--- 4MB（既定）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT o.status, i.quantity
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id;

SET work_mem = '64MB';
\echo '--- 64MB'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT o.status, i.quantity
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id;

RESET work_mem;
\echo '--- 並べ替え（4MB）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders ORDER BY created_at DESC;

SET work_mem = '128MB';
\echo '--- 並べ替え（128MB）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders ORDER BY created_at DESC;
